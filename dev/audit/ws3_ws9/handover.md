# WS3/WS9 continuity handover

State of 2026-12-30, 14:22 (machine clock; read `date` before stamping). Contingency only: the maintainer has authorized
no role transfer. Kept current at checkpoints and material state changes.
`<home>` stands for the user's home folder; worktrees are under
`<home>/ledgr-wt/`.

## State at 14:28, 2027-01-02 (newest of all): frozen store rebuilt, recorded H1 set found and assessed

Nothing of mine is running. No window is open. H1: **run nothing before the coordinator
answers the assessment.**

1. **Rebuild on the frozen commit: DONE, passed.** Record:
   [frozen_store_rebuild/README.md](frozen_store_rebuild/README.md). Libraries
   `<home>/ledgr-wt/ws3-ws9-env/lib-e913cfc8` and `lib-research-e913cfc8`; driver and results in
   `E:/ledgr-tmp/lake-rebuild-e913cfc8`; the store is a new folder named for the frozen commit
   under the private adapter folder. "Production lake" in the plan means this sealed store,
   not the canonical vendor file (coordinator, from macro plan lines 342 to 346).
2. **H1: the recorded set exists.** One folder per H1 record (Cuts 52, 54, 55, 56, 57) in the
   private data root's scratch folder, named `h1-rev3-<cut>-<base commit>`; each holds
   `driver.py`, `parity.R`, `reads.R`, `registration.json`, `supplement/h1/h1_worker.R`,
   `frozen/`. Cut 52's and Cut 56's registration digests equal the public records; every
   registration pins the five files beside it (`pins_check.R` in my scratchpad, booleans
   only). Cut 57's arms were base `be7c1d87` and candidate `e9b46a70`, so today's base is
   Cut 57's candidate. Script copies for reading: `E:/ledgr-tmp/h1-recorded-57` (originals
   untouched; registration and records never opened).
3. **Assessment sent (14:27).** The set is reusable. Still needed: the two worker lines that
   drop `run_id` before the fills and equity digests (maintainer's decision, open): booleans
   against the Cut 57 record show the base reproduces the recorded economics with the
   recorded worker, the candidate differs only in those two digests, and with the two lines
   both arms equal the record. Parameters to replace are literals inside `driver.py` and
   `parity.R`. Arms must be built in the record folder by the private build script (lib, ext,
   w1, verified); whether that script runs on the frozen build is not known. The recorded
   register and measure steps refuse unless High performance and mask `0xFFFF`, so a
   full-chain rehearsal needs its own slot; I recommended one (about 30 minutes, labels
   only) and a 45-minute window for the attempt. My drafts in worktree `prep-h1`
   (`h1_entry.R`, `h1_controls.R`, `h1_window_draft.csv`) are superseded unless the
   coordinator says otherwise; the controls trial of the draft is dropped.
4. **Search lesson.** Two of three name searches were void (a typed PowerShell parameter
   joined the name list into one string; "matches 0" everywhere). A search script is
   checked against a folder with a known match before its "nothing found" is reported.
5. Leftover list sent; nothing deleted; deletion is the maintainer's.

## State at 14:04, 2027-01-02 (superseded where the section above differs): worker memory window done, product frozen

1. **Worker memory window: DONE, passed.** Record:
   [worker_memory_window/README.md](worker_memory_window/README.md). Second attempt 13:09:42 to
   14:01:23, three rounds pass, host restored; closed by release update 147. The first attempt
   (13:00:30) was refused at preflight: two R consoles of the editor (`ark.exe`), which the
   runner counts and my start check did not. Rule since then: the start check uses the
   runner's own name list, the last dry run uses the real host check, and the observed value
   must read "pass". Nothing is open on this window except the store copies (item 5).
2. **Product frozen** at `e913cfc86ab01cc5eb8657063c5357e93229a2c4` (release update 144,
   `product_freeze.md` on the plan branch). Same package code as the measured candidate
   `ebc9cb24a`. The v0.2.2 comparison is accepted with its limits, verdict `GATE_DIFFERS`, no
   new v0.2.2 runs.
3. **H1, still mandatory before publication, against the frozen product.** Open with the
   maintainer: the worker change (`run_id` left out of two digests) and the window. Asked of
   me by update 144: find `h1_worker.R`, `parity.R` and `reads.R` of the Cut 52/54/56
   supplement (found or not, date, digest, match with the record). Then one shared-mode trial
   of the `h1_controls` row through the runner's path, announced to the coordinator first.
4. **Asked by the coordinator, not started:** command, duration, disk need and fate of the
   present lake for a production lake rebuild on the frozen product. Report only.
5. **Leftover stores, nothing deleted:** three copies of 7.22 GiB under
   `memory-window/run-2`, the observer trial copies, the parity long-window store and the H1
   smoke outputs. One list with sizes goes to the coordinator; deletion is the maintainer's.

## State at 11:23, 2027-01-02 (superseded where the section above differs): gate change in review, memory window prepared and closed

Maintainer's seventieth message (plan branch, update 141, `9f81be934`):
gate change, observer limit, the `common.R` change and one memory window
approved. Not approved: the H1 worker change and any H1 window.

0. **Gate, FINISHED at 11:26 (supersedes item 1 below).** Review verdict
   `SOUND`; the one comparison run is done: 15 of 15 tables, exit 1,
   `GATE_DIFFERS`; aggregate record committed in
   `parity/private_v022/` (README with the owner table). Unproven owner only
   for sweep rows 1 and 2 and 37 of 702 walk-forward metric values; with the
   maintainer through the coordinator (update 142). No new v0.2.2 runs and
   no further gate change unless he asks.
1. **Gate.** Change committed locally in the private adapter worktree
   (`638bb49`): in `grid_rows()` key and grid row are one-to-one within a
   fold; the selected key is looked up among that fold's train keys. Demo 25
   of 25 (two new cases). Focused review running: Codex `01a2d52f-...`, task
   `E:/ledgr-tmp/gate-review-1/REVIEW_TASK_4.md`, files in `round-3`,
   deliverable `review_4.md`. On `SOUND`: ONE comparison run with the nine
   arguments of the gate's header into a new detail folder
   (`.../v0.3.0-candidate-ebc9cb24/gate-detail-3`), console to
   `E:/ledgr-tmp/private-worker-port/gate-run-3.out.txt`; the earlier record
   (`gate-run-2.out.txt`, `gate-detail-1`, `-2`) stays untouched. Any other
   verdict: no further change, send it to the coordinator (the maintainer
   decides). Report: exit status, record path, the two walk-forward lines,
   and per difference the count, largest size and proven or unproven owner.
2. **Memory window, NOT OPEN.** Merge `216452c34` on
   `audit/ws3-ws9-campaign` (pushed). Launcher
   `E:/ledgr-tmp/night-prep/campaign-launch/memory-window-launch.ps1`,
   SHA-256 `6a16005944d16850c16c18a9e66bc492acda7727f201dba513c0c7bf9d6b2326`.
   Scheduler dry run done and checked by the coordinator (report
   `E:/ledgr-tmp/night-prep/memory-window-dry/launcher-112129`). **No edit
   to the launcher and no commit on the campaign branch before the window**,
   or the dry run is repeated. The window opens only by the coordinator's
   numbered update; earliest start 13:00, latest end midnight, one attempt,
   no retry. Before it: reviewer ended, nothing of mine running, R count 0,
   and a message to the coordinator saying so. Start:
   `window-start.ps1 -Name <ledgr-...> -Launcher <launcher> -Sha256 <digest>
   -Log E:/ledgr-tmp/night-prep/campaign-launch/memory-window-task.log
   -Head 216452c34d39c9ca821114ec5fb70d42cc3d6859
   -Report E:/ledgr-tmp/night-prep/memory-window/run-1` (as for window C).
   During the window both sessions idle. Hand-back: exit code, row verdicts,
   start and end, surviving processes, power plan, affinity; every launch
   and the largest peak per cell, no averages; no deletion (list only).
3. **H1.** Twelve-job smoke in shared mode ended as expected
   (`INVALID_ATTEMPT reason=origin_or_host`, 12 jobs, 12 handshakes, 5.3
   min; labels only, never read the per-arm figures of a smoke). Drafts,
   uncommitted, in worktree `prep-h1` (`prep/h1-row`): `night/h1_entry.R`,
   `night/h1_window_draft.csv`. Still owed: the controls row ahead of the
   attempt row in the same campaign, the real registration after the freeze.

## State at 11:06, 2027-01-02 (superseded where the section above differs): waiting for the maintainer on four points; H1 arms ready

Nothing of mine is running. No window is open. **Do not issue `rm` from the
shell: it waits for a permission prompt and stalls the session (this cost
about eight hours today); no deletion through another tool either.**

Waiting for the maintainer (through the coordinator), do not act before:
1. **Gate, walk-forward tables.** The reviewed gate (`f8829e4`, private
   adapter worktree) refuses `wf_folds` and `wf_scores`
   (`candidate_key_not_stable`): candidate keys are per fold on both builds
   (the key contains the execution seed). Proposed third change: two lines in
   `grid_rows()` (key and row one-to-one within a fold; selected key among
   that fold's train keys), one demo case, a short check by the same
   reviewer (Codex `01a2d52f-3700-72e3-88ab-9244f0d0eccc`), then the gate run
   again with a new detail folder. The other 13 tables stand as the reviewed
   record (`E:/ledgr-tmp/private-worker-port/gate-run-2.out.txt`).
2. **Worker-memory window.** Sheet `night/memory_window_3x6.csv` (three
   rounds of six cells, 18 launches, estimate 18 and limit 28 per round) on
   `prep/worker-memory-observer` `8c543892a`, accepted by the coordinator
   (its own tokenizer check, digest `e4fcc4ee...`). Launcher prepared and not
   to be edited after its digest:
   `E:/ledgr-tmp/night-prep/campaign-launch/memory-window-launch.ps1` (end
   at start plus 88 minutes; refuses unless python is
   `<home>/miniconda3/python.exe` 3.13.2 from PowerShell and from R). On the
   maintainer's yes: merge the branch into `audit/ws3-ws9-campaign` (it
   carries the one change to the frozen `measure_private/common.R`,
   `84f8ef344`), take the launcher's digest, dry run through the scheduler
   (`task-dry.ps1`; read the mode marker; compare the python lines), report;
   the coordinator then opens the window by a numbered update. Start with
   `window-start.ps1` as for window C (`-Head` = the merge commit). The
   window is one launched task; the runner restores the host itself.
3. **Observer limit.** Worker identity is by count, ancestry and presence
   (README "Limits"); named to the maintainer, not yet accepted.
4. **H1 checker.** The registered checker compares digests of whole fills
   and equity tables between arms; the candidate has a `run_id` column the
   baseline `e9b46a70` lacks, so it would refuse although every shared cell
   is equal (smoke: 8,798 fills rows, 7,213 equity rows, 0 differing cells).
   Options sent: digest without `run_id` in the worker (recommended), drop
   the digests from the checker's tuple, or another baseline.

Trials behind the sheet (trial figures only): final-form round through the
runner's own tokenizer and process start, 26 of 26 commands exit 0, 21.6 min
on a busy machine (`E:/ledgr-tmp/worker-memory/trial-6`); kill test with the
runner's own guard PASS (`kill-test-1.console.txt`; script
`observe/guard_kill_test.R`). Lesson: the runner starts only the fixed
Rscript with an existing script; a sheet command must be tried through the
runner's own path, a dry run does not show it.

H1 preparation so far (all shared mode): libraries
`<home>/ledgr-wt/ws3-ws9-env/lib-e9b46a70` and `lib-research-e9b46a70`
(baseline), `lib-ebc9cb24` and `lib-research-ebc9cb24` (candidate); stores
and state files `E:/ledgr-data/sharadar/ledgr-adapter/ledgr-v0.3.0-long-{e9b46a70,ebc9cb24}-h1-1/h1-state.json`
(content equal to the v0.2.2 reference; equal snapshot root); worker smoke
on both arms and stages passed (`E:/ledgr-tmp/h1-prep-2/h1-smoke.ps1`,
outputs under `E:/ledgr-data/reference/v0.3.0-h1-smoke/smoke-1`). Owed:
sustained controls and native qualification (need a slot), dispatch, reader
and heap controls, draft registration, night row, twelve-job loop smoke on
the synthetic fixture. Run sheet: `E:/ledgr-tmp/h1-prep/h1_report.md`.

Leftovers, not deleted, listed to the coordinator for one request to the
maintainer: store copies of the observer trials (about 7.2 GiB per private
round: `trial-2`, `trial-5`, `trial-6` under `E:/ledgr-tmp/worker-memory`),
the parity long-window store (0.58 GiB), H1 smoke outputs, and the stale
untracked `night/memory_window_rounds.csv` in the observer worktree.

## State at 08:40, 2027-01-02 (superseded where the section above differs): two comparisons finished, private gate and observer in review rounds

Read updates 139 and 140 on the plan branch. No window is open (the
maintainer's approval covered the morning; the coordinator asks about the
afternoon).

- **Pin parity on `ebc9cb24a`: finished and confirmed by the coordinator**
  (update 140). Branch `prep/parity-candidate` `9f68df376`, pushed:
  0 unowned, 1,041 differences owned by Cuts 65, 72 and 75; the 16 worker
  cases rerun with workers and equal; `fe_declared` recovered by name, 104
  keys and 728 values equal.
- **Dense oracle on `ebc9cb24`: finished** (audit branch `56aae8b32`): all
  five records equal those on `4bbd890d` apart from the build label; the two
  unproven owners stay unproven.
- **Private v0.2.2 comparison.** All six workloads ran. First look (not the
  record): fills identical in all four single runs, folds identical, row
  counts equal everywhere; ledger differs only in the order of
  corporate-action cash postings inside a pulse; equity, cash and metrics
  differ in last digits; seeds differ. Attribution tests 1 to 4 pass with no
  exception (operator scripts and their printed counts are committed in the
  private adapter worktree, `experiments/ledgr-v0.3.0-parity/`): order owned
  by `e8287b3bd` (WS111), cash rule by `b9fa01adf` (Cut 50), seeds by
  `b41c7aeea`; no strategy draws random numbers. Sweep rows 1 and 2 and 37
  walk-forward values: consistent, not proven.
  Gate: first review NOT SOUND, round 1 (`5ef1dbd`) re-checked NOT SOUND on
  candidate identity, round 2 (`f8829e4`: candidates keyed by each build's
  own grid labels, `grid_labels.R`; label files
  `E:/ledgr-tmp/private-worker-port/grid-labels-{reference,candidate}.csv`)
  is with the reviewer now (Codex `01a2d52f-3700-72e3-88ab-9244f0d0eccc`,
  task `E:/ledgr-tmp/gate-review-1/REVIEW_TASK_3.md`, result `review_3.md`).
  If that is again not sound it goes to the maintainer through the
  coordinator; no third round by me. If sound: run the gate (nine
  arguments; detail folder must be new, for example
  `E:/ledgr-data/reference/v0.3.0-candidate-ebc9cb24/gate-detail-2`), report
  it with the attribution table beside it; it will print DIFFERS for the
  ledger order, last digits and seeds.
- **Observer (M3).** Built; independent review: job peak and ending sound,
  worker identity NOT SOUND; correction 1 done (exact count, presence);
  correction 2 running (Codex `01a2d529-305c-7690-bb2a-63fe9b6e86be`, brief
  `night/codex_task_worker_memory_3.md` in worktree `prep-observer`): free
  memory and thread counts per poll, presence over the workers' own span,
  one job per worker count for the private row. I added the wiring mode
  `private-grid-book-cell` to `night_wiring_inputs.R` there (uncommitted).
  The change to `measure_private/common.R` (pid and creation time in the
  grid launch record) is known to the coordinator and named to the
  maintainer. Trials, shared mode, `E:/ledgr-tmp/worker-memory/trial-2`: the
  synthetic row passed (2.7 min); the private row in the old three-cell form
  was running at 08:36. Owed: replay `check` on the trial records, the
  reviewer's re-check including `capture.py`, one real private cell in the
  final form, sheet line (one launch per cell; about 25 estimated, 50
  limit), commit and merge into the campaign branch, launcher and dry run.
- **H1:** after the gate run that counts.

## State at 07:58, 2027-01-02 (superseded where the section above differs): three comparisons and the memory observer in progress

Authority: plan branch, updates 136 to 139; maintainer's sixty-ninth message
(one exclusive worker-memory window, approved for the morning only, NOT
open; the coordinator asks about the afternoon). This session was suspended
from about 01:19 to 07:45. Order: the three comparisons, observer, then H1.

| Work | Where | State |
| --- | --- | --- |
| Pin parity on `ebc9cb24a` against `5bec69a3e` | Worktree `<home>/ledgr-wt/prep-parity-candidate`, branch `prep/parity-candidate` (uncommitted: `parity/candidate_comparison.md`, `pin_candidate_run.R`, `pin_candidate_compare.py`, two briefs); scratch `E:/ledgr-tmp/pin-port-all/prep41` | Codex reports 0 unowned, 962 differences owned by Cuts 65, 72, 75; the coordinator confirmed the owners. Owed and running (Codex session `01a2d3ba-66c1-7cf3-81ca-b4692703a3e5` resumed, log `E:/ledgr-tmp/pin-port-all/prep41-codex-2.log`): the 16 worker cases my first brief made it skip, and `fe_declared` (104 trade keys, direct events) |
| Dense oracle port on the candidate | `parity/dense_port.R <lib-ebc9cb24> <repo root> <out dir>`, under a minute | Not run yet. After the private workloads; compare kinds with the `4bbd890d` list; two owners stay unproven unless the run settles them |
| Private v0.2.2 comparison | Private adapter worktree `<home>/ledgr-wt/research-adapter-v030`, `experiments/ledgr-v0.3.0-parity/` (`worker.R`, `gate.R`, `column_lists.txt`, `definitions.R`, `gate_demo.R`), local commit `448cc90`, not pushed. Operator scripts `E:/ledgr-tmp/private-worker-port/` (`run-worker.ps1`, `headers.R`, `make_state.R`, `roundtrip_check.R`) | Six defaults accepted 2026-12-29. Round-trip: four strategies admitted. Disposable long-window store built by the candidate, content equal to the v0.2.2 reference (25 keys). Four of six workloads done, row counts equal; `w2_minvar` and `w4_sweep` running. Gate demonstration 7 of 7. No value compared yet. Next: add the sweep's candidate-side columns from the header, commit, run the gate (a first look), fresh-session review of the gate (`E:/ledgr-tmp/gate-review-1`, Astra high, needs a slot), attribute differences; an unowned outcome difference goes to the coordinator at once |
| Worker-memory observer (M3) | Worktree `<home>/ledgr-wt/prep-observer`, branch `prep/worker-memory-observer`; brief `night/codex_task_worker_memory.md`; Codex Astra medium `01a2d529-305c-7690-bb2a-63fe9b6e86be`, log `E:/ledgr-tmp/worker-memory-codex.log` | Building. Then: my review, one real smoke with workers, an independent review, sheet line with launches per cell, estimate and hard limit inside 90 minutes. Neutrality check and the 16-slot record are dropped for v0.3.0 |
| H1 | `E:/ledgr-tmp/h1-prep/h1_report.md` | After the private comparison. Baseline `e9b46a70`. Window needs its own authorization |

The coordinator wants a message at: worker rerun result, private first
look, gate review verdict, observer review verdict, real trial.

## State at 00:31, 2027-01-02 (superseded where the section above differs): assessment pushed, private walk-forward trial passed

Authority: plan branch, update 130 and the coordinator's message of
2027-01-02, 00:12. Campaign branch `audit/ws3-ws9-campaign` at `38b06c3e1`
(pushed): the oracle repair `e8501f92a` and the multi-lot fill reference
`7e7e5048b` are merged.

- **Assessment:** `dev/audit/ws3_ws9/short_run_assessment.md` (`7d3877540`).
  No new timing. Both differences are fixed work per committed run outside
  the pulse loop; counts and the probe of 2026-12-28 point at the number of
  append calls; no time is attributed to a part on the candidate. Horizon
  entries are the coordinator's to consolidate.
- **`walk_forward_private`:** the repaired oracle passed all 22 labelled
  calls on a new disposable copy (`walk_diagnosis_2.R`, started by
  `walk-diagnosis-run-2.ps1`, both in
  `E:/ledgr-tmp/night-prep/campaign-launch/`; copy deleted). The one
  shared-mode trial of the row's chain passed, 00:14:50 to 00:30:10
  (`walk-trial-4.ps1`, folder `E:/ledgr-tmp/night-prep/private-fg-smoke-4`):
  book, schedule (15.1 min, two observations, peak 1.77 GiB), schedule-check,
  aggregate (one cell, count 2, pass). The sheet line went to the coordinator:
  `night2.csv` line 9 with 16 and 32 minutes. No window is authorized; the
  window is the maintainer's.
- **Window C ran, 00:42:16 to 00:57:16 (maintainer's sixty-eighth message,
  update 134): `walk_forward_private` pass.** One attempt. Row 14.9 minutes,
  four commands `PASS`, `aggregate.csv` one cell, count 2, pass, median
  166.6 s (the shared trial of 00:14 gave 170.5 s and stays a trial). Peak
  1.87 GiB. Balanced restored, fresh mask 16777215, no R, task removed.
  Report `E:/ledgr-tmp/night-prep/repeat-window-c/run-1`; task log
  `.../campaign-launch/window-c-task.log`. Confirmed and closed by the
  coordinator; binding evidence for the row. The run's 4 store files
  (2.45 GiB) were deleted after the coordinator's confirmation; records,
  logs, sidecars and `aggregate.csv` stay. The preparation entry below is
  kept as the record of how it was started.
- **Window C prepared (00:33):** sheet
  `night/repeat_window_c.csv` on the campaign branch (`213088d60`, pushed),
  launcher `E:/ledgr-tmp/night-prep/campaign-launch/repeat-window-c-launch.ps1`
  (SHA-256 `fa7f8d24...`; end time = start + 64 minutes; report
  `E:/ledgr-tmp/night-prep/repeat-window-c/run-1`, which does not exist).
  Its dry run through the scheduler on the real clock passed (report
  `.../repeat-window-c-dry/launcher-003259`: marker "dry-run; read-only
  probes", no child launched, no result folder). The window opens only by a
  numbered update from the coordinator after the maintainer's answer: one
  attempt, no retry, host checks and restoration as in windows A and B
  (start with the scratch `window-start.ps1`; rewrite it from the window B
  record if the scratch folder is gone).
- **Deleted after the coordinator's confirmation:** the six store files of
  the two trial folders (3.68 GiB); records, logs and `aggregate.csv` stay.
  Worktree `prep-window-b` removed (clean, tip on the remote).
- **Memory items:** unchanged, observer not qualified.

## State at 21:36, 2027-01-01 (superseded where the section above differs): two repeat windows done

Authority: plan branch, maintainer's sixty-third to sixty-sixth messages and
updates 122 to 128. Campaign branch `audit/ws3-ws9-campaign` at `de3c6a4d8`
(worktree `prep-window-b` = `prep/window-b`, same commit, can be removed).

| Window | Rows | Result |
| --- | --- | --- |
| A, 20:12:57 to 20:39:43, sheet `night/repeat_window_a.csv` | `schur_fold` (label schur-run-2), `b_control_run500`, `b_compare_run500` | All pass. Schur full run 1.120 / 1.000 / 1.120 (build, helper, original), fold 0.978 / 0.993 / 0.971, economics equal. Build and original are confirmed regressions on the full-run clock; the maintainer accepted them for v0.3.0 only. Control 0.977 (margin 4.64%), comparison 0.149, candidate arm spread 8.2% |
| B, 20:55:02 to 21:25:09, sheet `night/repeat_window_b.csv` | `assembly_recheck`, `sharadar_grids_second` | Both pass. Assembly sweep 0.713, walk 0.756 (trigger at 0.85 not fired). Second 100-candidate run 389.4, 210.3, 115.3 s at 1, 2, 4 workers (first run 391.6, 214.5, 119.2) |
| C, 2027-01-02, 00:42:16 to 00:57:16, sheet `night/repeat_window_c.csv` | `walk_forward_private` | Pass. Two observations, median 166.6 s, peak 1.87 GiB, row 14.9 minutes |

Reports `E:/ledgr-tmp/night-prep/repeat-window-a/run-1` and
`.../repeat-window-b/run-1`, checks beside them in `checks/`. Launchers,
task logs and the runner-install check: `E:/ledgr-tmp/night-prep/campaign-launch/`.
Both tasks removed, Balanced restored both times. The second run's 12
disposable copies are deleted; its 3 records stay.

Assembly fingerprints replaced under the maintainer's five conditions
(`f27ed2495`): roots `29a89442...` and `ec20f7d4...`; the protocol's closing
section records the old ones and the cause. New libraries
`E:/ledgr-tmp/night-prep/repeat-window-prep/assembly/lib-ed259ed0` and
`lib-ebc9cb24`. `night_wiring_inputs.R` has the mode
`private-grid-book-second` (three records).

Open now:
- Short-run and Schur assessment (sixty-third message): deliverable
  `dev/audit/ws3_ws9/short_run_assessment.md`, at most three pages, held
  until the coordinator sends the Codex source trace (starts 00:07 on
  2027-01-02). Counts are done on both builds, untimed:
  `E:/ledgr-tmp/night-prep/short-counts/`. One committed short book: 72
  statements, 4 appends, 2 commits on v0.2.2; 178, 19 and 4 on the candidate.
  New per-run appends: `parameter_nodes` and `parameter_owners` (3 each,
  Cut 54), `run_features` (Cut 53), four `run_diagnostic_*` tables (Cut 43),
  `run_diagnostics`, `run_completion`. No time is attributed to counts; a
  clocked split would be one consolidated proposal (the driver's profile
  mode was not run, by the coordinator's instruction).
- `walk_forward_private`: diagnosed at 21:38 on a disposable copy of the kept
  study store (`E:/ledgr-tmp/night-prep/campaign-launch/walk_diagnosis.R`,
  started by `walk-diagnosis-run.ps1`; labels only): the stop is
  `stopifnot(nrow(history) > 0L)` in `p28_oracle`; the first fold's test run
  has no decision history for the first universe instrument. Repair
  `prep/walk-private-repair` `e8501f92a` (six lines, kind heldout only),
  confirmed by the coordinator in update 130. On 2027-01-02, by day and
  shared: (1) the diagnosis script once from the repair worktree
  (`<home>/ledgr-wt/prep-window-b`) on a new disposable copy; (2) if all
  calls pass, merge `7e7e5048b` (`prep/n2-walkref`) and `e8501f92a` into the
  campaign branch and run the one private trial of the row; (3) if it
  passes, send the coordinator the sheet line. The window is the
  maintainer's.
- Memory items: unchanged, observer not qualified.

## State at 19:47, 2027-01-01 (superseded where the section above differs): the campaign has ended

The binding campaign ran once, 12:51:25 to 19:33:07. 15 of 15 rows reached,
13 pass. Balanced restored, a fresh process's mask 16777215, no R process;
task `ledgr-campaign` removed. Nothing is repeated; every open item below
goes to the maintainer through the release coordinator. Until he decides,
nothing is prepared that changes a pin, a protocol, the sheet or the private
drivers.

Store copies deleted 2027-01-01 after the checks (maintainer's fifty-seventh
message; list confirmed by the coordinator): exactly the patterns of
`night/campaign_launch.md`, 96 + 7 copies, 30 single-copy folders, 26 empty
folders, 79.9 GiB. All records stay, including the 24 grid records.

Next, on 2027-01-02 by day, shared and untimed (coordinator's request,
obligation 6): `night/measure/short-book-audit.R --mode=counts` once on
v0.2.2 and once on `ebc9cb24`, to name the extra statements, appends and
transactions of a short committed run; `--mode=profile` once per arm as a
diagnostic, labelled as such, if it runs as it stands. No binding timing, no
new driver.

Records: report `E:/ledgr-tmp/night-prep/campaign-2027-01-01/run-1`;
morning checks `.../campaign-2027-01-01/morning-checks`; cause of the
assembly stop `.../campaign-2027-01-01/assembly-cause`. Private trees
(`sharadar_grids`, `synthetic_grids_remaining`, `reads_private`) stay
private; only labels, `aggregate.csv` and the screened clock files were read.

| Row | Verdict | Note |
| --- | --- | --- |
| `cut43_gate` | pass | `CUT43_GATES_PASS`, ten gates; labels equal 10 of 10; binding check holds |
| `schur_fold` | pass | Fold clock 0.982 / 1.012 / 0.993 (build, helper, original); full run 1.129 / 1.060 / 1.197; economics equal, 42 observations. Four comparisons exceed 1.00: the revision-4 rule's full repeat is owed |
| `verified_open_calibration` | pass | A/A valid, pair check pass |
| `verified_open_comparison` | gate_miss | Pair check valid, MISS: `tiny_bars` +15.3 ms, `tiny_facts` +16.0 ms (limit 10), `sharadar_default` +7.1 ms (a saving was required), `sharadar_one` +10.9 ms (maintainer) |
| `verified_open_v2` | pass | 14 main, 4 order controls, 2 traces; identities and books equal |
| `b_aa` | pass | A/A valid; ratios 1.0019, 1.0029, 0.9990; margin 2.1% |
| `b_compare` | pass | Against v0.2.2: runs 0.365, 0.208, 0.145, 0.279; cold book 1.380; 100 books 1.626; sweeps 0.932; grid 0.373. `run_500x1260` candidate spread 6.3%: its A/A returns |
| `sharadar_grids` | pass | 24 of 24 planned records; 42.4 min. The second 100-candidate run fires as written at two and four workers (20% and 42% below the 10-candidate figure per candidate) |
| `synthetic_grids_remaining` | pass | |
| `synthetic_grids` | workload_fail | Commands 1 to 23 exit 0. The assembly runner refused at slot 1 on the install root. No timing exists |
| `reads`, `walk_forward`, `reconstruction_peak` | pass | |
| `reads_private` | pass | 30 clock files |
| `short_book_split` | pass | `SHORT CHECK PASS 20 observations`; 1.658; +0.255 s per committed book, constant over the series |

Morning checks (all hold): sidecars 48 of 48 and 128 of 128 with the pinned
versions, 16 threads, debug off; ten checker replays identical to the row
logs; both verified-opening receipts; window capture differs from the
precheck `668841b2...` only in mode, command, affinity and the masked thread
count; the ten frozen harness and protocol files equal the calibration's.

Order of reading, 2027-01-01: a search for verdict words displayed the gate
row's tables to the WS3/WS9 agent before the labels check had run; labels and
window capture then held, and nothing was changed or rerun.

Cause of the assembly stop: the install roots in `ws3-assembly-1` were
provisioned in a session with `LC_ALL=C.UTF-8`, which R cannot set on
Windows, so R ran in the C locale; the launch sets
`English_United States.utf8`. R writes the native encoding into every
serialization header, so ten serialized files of the installed package
(`Meta/*.rds`, `help/aliases.rds`, `data/Rdata.*`) differ by the string
`UTF-8` against `ASCII`. The runner's install in the launch environment
gives root `29a89442...`; under `C.UTF-8` it gives the pinned `41463f71...`.
The candidate pin was provisioned the same way. Both pins need
re-provisioning under the launch's locale (a pin change, the maintainer's),
and the runner's own install must be compared with them by day before any
window. That comparison was never made before the launch.

Owed, for one later exclusive session if the maintainer wants it (estimate /
maximum minutes): Schur repeat 12 / 24, ready; A/A for `run_500x1260`
7 / 14, one new sheet line; second 100-candidate Sharadar run 20 / 40, needs
a three-record book in `night_wiring_inputs.R`; assembly recheck 16 / 32,
needs the corrected pins. Still deferred as before: the four memory items
(observer not qualified) and `walk_forward_private` (driver repair,
`prep/n2-walkref` unmerged).

## State at 12:57, 2027-01-01 (superseded by the section above)

THE BINDING CAMPAIGN IS RUNNING. Do not start R, Codex, a trial, a commit or
any git command in the campaign checkout until it has ended. No second
launch for any reason.

- Started once at 12:51:25 through the Windows scheduler: task
  `ledgr-campaign` (priority 4), launcher
  `E:/ledgr-tmp/night-prep/campaign-launch/campaign-launch.ps1` (SHA-256
  `f042b234...`, with a line that sets `HOME` to `<home>`), precheck
  `668841b2...` taken inside the scheduler, campaign checkout `5c0784c77`,
  sheet `night/campaign.csv` (15 rows), end time 2027-01-02T12:00:00. Plan
  branch: updates 118 and 119, maintainer's sixtieth and sixty-first
  messages.
- At 12:56: window capture exit 0, first row (`cut43_gate`) started, High
  performance set, task running. Report folder
  `E:/ledgr-tmp/night-prep/campaign-2027-01-01/run-1`; task console copy
  `E:/ledgr-tmp/night-prep/campaign-launch/campaign-task.log`.
- On the estimates it ends near 22:10 (558 minutes); at the maxima by noon.
  A watcher in this session asks the scheduler every two hours whether the
  task has ended. Look no more often than that.
- When it has ended: read `steps.csv`, `not_reached.csv`, `actions.csv`,
  `preflight.csv` and the label lines of the task log (`WINDOW_CAPTURE_EXIT`,
  `RUNNER_EXIT`, `TASK_END`); check restoration by hand (plan Balanced, a
  fresh process's affinity 16777215, no R process); report to the release
  lead; then `Unregister-ScheduledTask -TaskName ledgr-campaign`. Nothing else
  is read, deleted or summarized before the morning checks of
  `night/campaign_launch.md` and `night/night1_launch.md` ("In the morning").
  Private rows: labels, `aggregate.csv` and the clock files through
  `night/read_private_clocks.R` only. If the power plan is still High
  performance with no runner alive: `night/restore_plan.R`, and it goes to
  the maintainer.
- Both rehearsals passed today (Schur 9.5 min from this session; short books
  20.1 min through the scheduler). A failed or invalid row in the campaign
  goes to the maintainer after the run.
- Found before the start, see memory `reference-scheduler-environment`: a
  scheduled task has no HOME, so R would have read the user's Documents
  `.Rprofile` and `.Renviron`; and the gate's window capture compares the
  git executable's path with the precheck. Both fixed before the launch.

## State at 11:34, 2027-01-01 (superseded where the section above differs)

Campaign branch `5c0784c77`, tree clean. Nothing is authorized to launch.

- Maintainer's direct decisions today (to this session, passed verbatim to
  the release lead): higher limit for `synthetic_grids` (170 / 260, on the
  sheet at `12c53feb0`); the refused Schur launch does not count as the
  attempt; short-book rehearsal and campaign start through the Windows
  scheduler ("2: yes", "3: scheduler"); campaign authorization "pending";
  `walk_forward_private` deferred (its one trial refused:
  `expected_run_mismatch`, after the study's own check had passed).
- The Schur launch at 11:13 was refused at the argument check: the runner
  allows `--until` at most 24 hours ahead. NO launch with
  `--until=2027-01-02T12:00:00` before 12:00. Last dry run before any launch
  uses the real clock (no `--now`).
- At 12:00: real-clock dry run of the Schur line (scratchpad `run-in.ps1`
  from the campaign root, with `--dry-run --simulate=host_check:pass`) and of
  the short-book launcher (`-DryRun`). Report both; the release lead then
  opens the Schur period by numbered update. Schur is launched from this
  session as on 2026-12-31; short books through the scheduler.
- Scheduler files (local, `E:/ledgr-tmp/night-prep/campaign-launch/`):
  `campaign-launch.ps1` and `short-books-rehearsal-launch.ps1` (real, with
  placeholder copies the release lead checked; digests sent),
  `campaign-task.ps1` (registers one on-demand task: priority 4, interactive,
  no limit; start with `Start-ScheduledTask -TaskName <name>`, remove with
  `Unregister-ScheduledTask`). Test passed: parent chain below the service
  host, Normal priority, ran 10 min 52 s on its own; test task removed.
  For a real run register without `-DryRun`, `-Probe`, `-HoldSeconds`.
- Gate precheck for the report folder
  `E:/ledgr-tmp/night-prep/campaign-2027-01-01/run-1`: done, SHA-256
  `B12B7DBC...656E`; the release lead's applicability statement stands while
  registry, stores, packages and the ten harness files are unchanged.
- Labels on the final tree: Cut 43 10 of 10, version comparison 8 of 8,
  assembly 2 of 2, short books 1 of 1; preflight passes.
- Synthetic trial stopped after command 5 (file `STOP` still in its report
  folder: delete it before resuming with `row_resume.R` from command 6).
  Resume only after the rehearsals and if time allows before the launch.

## State at 11:05, 2027-01-01 (superseded where the section above differs)

Campaign branch `337312b7a`. Nothing is authorized to launch. Read on the
plan branch: updates 111 to 114 (maintainer's fifty-fifth and fifty-sixth
messages).

- Decided by the maintainer: sampler row, compatibility record, H1 and Q11's
  workspace evidence are deferred to a memory session; the first complete
  `sharadar_grids` run in the campaign is binding; one exclusive short-book
  rehearsal after the Schur rehearsal; ONE launch with `campaign.csv`. The
  computer is free today: rehearsals by day, each by its own numbered update.
- Order of the exclusive time: host check, Schur rehearsal, short-book
  rehearsal, then the campaign only after the maintainer's authorization.
  While a period is open both sessions stay idle.
- Schur rehearsal: line in `night/rehearsal_schur_2027-01-01.md`, report
  `E:/ledgr-tmp/night-prep/rehearsal-schur-2027-01-01/run-1`, nothing set in
  the environment, launched from this session with scratchpad `run-in.ps1`
  from the campaign root. Short-book rehearsal: `night/rehearsal_short_books.md`,
  with the campaign's environment lines (scratchpad `run-masked-in.ps1`
  masks as well; the runner masks itself, so either works). Read completion,
  verdict, slots, wall time, guard line; no ratios.
- Sheet: the release lead checked `893665332` byte for byte. OPEN with the
  maintainer: `synthetic_grids` 94 / 188 -> 170 / 260 (measured about 167
  min under shared load). Do not commit the figures before his decision.
- Running: (1) continuation of the `synthetic_grids` trial, commands 5 to 23,
  from worktree `n2-assembly`, report
  `E:/ledgr-tmp/night-prep/n2-assembly/owner-trial-1`; a file `STOP` in that
  folder ends it after the command in progress; resume with scratchpad
  `row_resume.R` from the first command not in `synthetic_grids-trial.csv`.
  (2) the one private walk-forward trial through the changed driver
  (`n2-walkref` `7e7e5048b`, accepted for that row only), records
  `E:/ledgr-tmp/night-prep/private-fg-smoke-3`. If it passes: report labels,
  wall, peak and whole quantities (scratchpad `whole_quantities.R`), merge
  `7e7e5048b`, add the row after `reads_private` at 25 / 50
  (`make_campaign_sheet.R ... with-walk-private`; the script still has
  `B_calibration` and 94: the committed sheet has `B`, edit by hand or fix
  the script first).
- Then: the gate precheck with the report folder
  `E:/ledgr-tmp/night-prep/campaign-<date>/run-1` on the sheet's last commit,
  SHA-256 to the release lead; the eight version-comparison cells on both
  arms once more.

## State at 10:50, 2027-01-01 (superseded where the section above differs)

Campaign branch `2860fae3c`. Nothing is authorized to launch. Everything
below was read on the plan branch (updates 107 to 110).

- Runner: `fix/night-until` (`4723a51e7`) merged. Every launch needs
  `--until=2027-01-02T12:00:00`, once, plain local time; a call without
  `--dry-run` is then live at any hour.
- Registered today: `ws3-integrated-1` (`6d477afb2`), `ws3-assembly-1`
  (`7134928ae`), `ws3-short-split-1` (`7960322f0`). All five registered
  folders equal their drafts.
- Combined sheet `night/campaign.csv` and note `night/campaign_launch.md`
  (`ebcdec8b8`): 15 rows, estimates 482, maxima 1,162. Dry run dry and
  passing (`E:/ledgr-tmp/night-prep/campaign-dry-2027-01-01/dry-1`). With the
  release lead for confirmation. Scratchpad `make_campaign_sheet.R` rebuilds
  it (`with-walk-private` adds that row at 25 / 50) and `campaign-dry.ps1`
  holds every launch setting.
- After the sheet's confirmation: take the Cut 43 precheck capture again
  with the report folder `E:/ledgr-tmp/night-prep/campaign-<date>/run-1` and
  send its SHA-256 to the release lead.
- Private inputs (operator-held): grids `E:/ledgr-data/reference/v0.3.0-campaign-e-2`;
  reads and walk-forward `...-campaign-fg-2` (`fg-1` is the failed first
  attempt, unused). Private reads row and profile pair pass their own
  commands on the candidate.
- `walk_forward_private`: the driver's fill reference refused the rebalancing
  study. Extension to several lots: `prep/n2-walkref` `7e7e5048b`, with the
  release lead for a fresh independent confirmation. NO private input through
  the changed driver before that. Cut-off about 15:00, else deferral. After
  confirmation: merge, private rerun of the row's chain (scratchpad
  `private-fg-chain.ps1`), then add the row to the sheet.
- Privacy slip, disclosed: one console output listed private identifiers.
  Do not open `tool-results/b7xhe3no1.txt` of this session; the maintainer
  decides on it. Operator scripts wrap driver calls in `invisible()`.
- Running: shared-mode trial of the `synthetic_grids` row from `n2-assembly`
  (stops at the paired runner's host admission by design); its time replaces
  the 94 on the sheet.
- Schur rehearsal: note updated (`--until`, start on the maintainer's
  release); dry run `dry-2` dry and passing. One attempt, by numbered update.
- Codex briefs: see memory `codex-brief-obstacle-rule`.

## State at 10:02, 2027-01-01 (superseded where the section above differs)

Objective changed twice this morning (plan branch, maintainer's fifty-second
and fifty-fourth messages; release lead's updates 105 to 107): BOTH campaigns
in one window, launched as soon as preparation is ready (fixed hours are
dropped), one combined sheet, runner option `--until` (release lead's commit
`95d271012` on `fix/night-until`, NOT merged before a numbered update).
Nothing is authorized to launch. The Schur repeat runs on the maintainer's
release of the computer, by numbered update, one attempt.

- Proposed for deferral (with the maintainer): `sampler_neutrality`, the
  compatibility record, H1, and Q11's phase and workspace evidence.
- Piece A, public driver pins: `prep/n2-drivers` `fb0550960`, confirmed by
  the release lead. Merge into the campaign branch after my trial of the
  three rows (reads passed: 108 commands, 5.5 min; the other two running,
  records `E:/ledgr-tmp/night-prep/n2-drivers/owner-trial-1`).
- Piece B, `ws3-short-split-1`: `prep/n2-short` `a0f2163d5` (build, 16
  threads, helper pin). Codex B2 is changing the evidence file names to the
  harness slot number (also the `short-manifest` block of
  `night_wiring_inputs.R`); review, commit, name the commit to the release
  lead, then one shared-mode run of the whole row. Registration needs the
  release lead's qualification and a numbered update.
- Piece C, `ws3-assembly-1`: worktree `n2-assembly`, edits uncommitted.
  Codex (third start) provisions the Cut 56 base freshly; if the pinned root
  `41463f71...` is not reproduced, stop and bring both values to the release
  lead. Nobody moves the historical pin.
- Briefs and reports: `E:/ledgr-tmp/night-prep/n2-briefs/`, `n2-drivers/`,
  `n2-short/`, `n2-assembly/`.
- Private grid row on the candidate: helper PASS, one real cell through
  schedule, check and aggregate PASS, dry run dry. Trials (shared mode,
  masked): 100 candidates PASS, 8.6 min, sweep 476 s, peak 1.84 GiB; 1,000
  candidates running. Four store copies per run stay on disk: about 58 GiB
  for the row. Records `E:/ledgr-tmp/night-prep/private-grid-smoke-2/`
  (private tree: labels and aggregate files only).
- Mine next: private descriptors for reads and walk-forward (operator
  script `prepare_reads_walk_real.R` in the scratchpad, not yet run; output
  folder `E:/ledgr-data/reference/v0.3.0-campaign-fg-1`); the private
  profile pair as a sheet row after `sharadar_grids` (it reads that row's
  `n10_w1_r1.rds`); the combined sheet, its dry run, the launch note.
- Transition check of update 104: `night/transition_check.R` and its
  self-test exist untracked in the campaign worktree, paused.

## State at 09:26, 2027-01-01 (superseded where the section above differs)

- The blocker of 02:58 is closed. Maintainer's fiftieth message of
  2027-01-01 (plan branch `a1c5bb469`, release lead's update 103): the
  corrected `ws3-integrated-1` may be registered, and the five limits are
  accepted for the Cut 43 gate run on the candidate, this run only. Neither
  authorizes night 1.
- Registered at campaign `6d477afb2`: the two draft files copied unchanged,
  `diff -r` of draft and registered folder empty. Masked check through the
  registered folder, untimed: candidate `ebc9cb24` 8 of 8, v0.2.2 8 of 8,
  `LABELS_EQUAL 8 of 8`, all 16 sidecar rows at 16 threads. Records
  `E:/ledgr-tmp/night-prep/candidate-ebc9cb24/registered/`.
- Launch note at campaign `775af9533` (status wording only): registration,
  acceptance of the five limits with the release lead's two conditions
  (window capture matches the calibration statement; labels equal before any
  gate result is read), candidate values.
- The candidate stays `ebc9cb24` (updates 100 and 103); its qualification
  was still running on the minimum-version checks.
- Left for the evening: dry run with the final settings on the quiet host
  before 22:00, one standalone verified-opening preflight, the comparison of
  each registered protocol folder with its draft. Schur repeat at 22:00 only
  on its own numbered update; night 1 only with the maintainer's explicit
  go-ahead.

## State at 02:58, 2027-01-01 (superseded where the section above differs)

- BLOCKER, with the maintainer: the sheet's confirmation found two defects
  in the registered `ws3-integrated-1` (rows `b_aa`, `b_compare`): it
  demands 24 DuckDB threads, but under the runner's mask `0xFFFF` the
  default is 16, so every slot is refused; and it names sidecars by process
  id. The correction is in the DRAFT folder only (campaign `9ac022358`,
  confirmed): check at 16, sidecars `slot_<n>.csv` with refusal. Do NOT
  copy it to `dev/bench/timing/protocols/ws3-integrated-1/` before the
  maintainer's answer is on the plan branch. After it: copy unchanged,
  `diff -r`, one masked rerun of both arms through the registered folder,
  commit, tell the coordinator.
- Also with the maintainer: five dispositions for the gate window that
  exist for the calibration only (texts in `night/night1_launch.md`,
  section "Cut 43 declaration").
- Every exercise for a night row runs masked: scratchpad `run-masked.ps1`
  (affinity 65535 plus the launch environment), then Rscript arguments.
- Candidate `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6` (integration; its
  qualification q15 is NOT finished; if the commit changes, repeat
  everything in this item, about 20 minutes): worktree
  `ws3-cand-ebc9cb24`, library `ws3-ws9-env/lib-ebc9cb24`. Masked results:
  Cut 43 cells 10 of 10, `LABELS_EQUAL 10 of 10`; version comparison
  through the draft 8 of 8, `LABELS_EQUAL 8 of 8` against the masked v0.2.2
  arm. Records `E:/ledgr-tmp/night-prep/candidate-ebc9cb24/`.
- Cut 43 precheck capture for the gate: done in shared mode,
  `E:/ledgr-tmp/night-prep/night1-2027-01-01/declarations/gate-precheck.csv`
  (SHA-256 `56A8FCD6...5312`, sent to the coordinator with the comparison:
  only the candidate's identity and label, output folder, attempt and
  checkout differ). Tonight's report folder is therefore fixed:
  `E:/ledgr-tmp/night-prep/night1-2027-01-01/run-1`; the window capture
  writes `gate-declaration.csv` beside the precheck. Scratchpad
  `gate-precheck.ps1` shows the exact lines. The ten frozen harness and
  protocol files equal the calibration attempt's copies.
- Launch note `night/night1_launch.md` at campaign `a5fb8943c`: environment
  lines (now also `R_LIBS_USER`, Rtools prefix, `WS9_SCHUR_STAMP` cleared),
  window capture lines, runner call, morning checks.
- Night 2 list (readiness file, section 7): stand-in pins, two
  registrations, and the same two defects in `ws3-short-split-1` (24
  threads; helper digest pin) and `ws3-assembly-1` (process-id sidecars).
  Not to be corrected today.

## State at 02:26, 2027-01-01 (superseded where the section above differs)

Authority added since 01:50: the maintainer's request to assess one
extended exclusive window, January 1, 22:30, to January 2, 12:00 (sent to
me directly and to the coordinator; it authorizes assessment and
preparation only). Updates 97 to 99. No binding night, no further rehearsal
and no extended window is authorized.

- Content rule for the verified-opening pair: DONE. Implemented
  (`3dd5ed537`), independently confirmed (update 99), registered again
  (`5117f2abc`, draft and registered folder equal). The eight real stores
  agree under it. Registry with digests: `registry_v2.csv` in the local
  private folder (the `registry.csv` there is the refused first attempt;
  keep, do not use). A preflight takes 15 to 20 seconds.
- Night 1 sheet: `night/night1_no_memory.csv` (seven rows, 257 / 514),
  launch note `night/night1_launch.md`, fallback sheet
  `night/rehearsal_night1_rows.csv` (five never-run rows), campaign
  `47388e766`. With the coordinator for its one confirmation: leave the
  three files unchanged until the verdict.
- Launch environment (new finding): `ws3-integrated-1` refuses every slot
  unless five thread variables are 1; the runner sets none. The launch is
  plain lines in one fresh PowerShell window: debug 0, five thread
  variables 1, locale as at the calibration, no `R_LIBS`, then one runner
  call. No script file. The Schur repeat keeps its own documented line with
  nothing set.
- Stand-in `ac9083936` results, untimed: Cut 43 cells 10 of 10 ok with the
  calibration's labels; version comparison 8 of 8 ok on both arms, labels
  equal; both Schur cells ok under the common environment; dry runs of both
  sheets confirmed dry. Records in
  `E:/ledgr-tmp/night-prep/standin-ac908393/` and `night1-dry-2027-01-01/`.
- Readiness and fallback report, including the extended window:
  `night/readiness_and_fallback_2027-01-01.md` (audit `9945cccd6`). The
  07:00 cutoff is operational; the runner only refuses to start a row at or
  after 07:00. No runner change today. The coordinator recommends to the
  maintainer: night 1, then the private grid row as a rehearsal in a second
  launch; not the pin move.
- Private grid row (campaign E), preparation covered by the forty-seventh
  message; running it on real inputs needs the maintainer. DONE at 02:31:
  operator script `prepare_grids_real.R` (scratchpad) copied the sealed
  current-format store to `E:/ledgr-data/reference/v0.3.0-campaign-e-2/`
  (`-e-1` is a failed first attempt, unused), wrote two reference runs and
  the descriptors `grid-descriptor-regular.rds` and
  `grid-descriptor-five-year.rds`, and checked them with the driver's own
  functions. The inventory helper passes on them and one real cell (10
  candidates, full history, one worker) passed through the confirmed driver
  in about 1.5 minutes (`E:/ledgr-tmp/night-prep/private-grid-smoke-1/`,
  private tree, labels only). Sheet and note: campaign `96d09edef`
  (`night/rehearsal_private_grids.csv`, `.md`); dry run passed. The
  schedule stops at the first failed run. Workload: the gate
  protocol's real experiment (momentum, monthly, members universe, zero
  cost), full history and the last five years, grids of 10/100 and 10/1000
  candidates. The slot order is fixed in the confirmed helper (small cells
  first); large-first would need a change. Then a one-row sheet and a dry
  run.
- Waiting for: the qualified candidate commit (coordinator sends it); then
  install (`install_build.R` on a detached worktree), both label checks,
  dry run. Tonight: quiet from 21:20, Schur dry run, launch at 22:00 on the
  numbered update.

## State at 01:50, 2027-01-01 (superseded where the section above differs)

Authority: maintainer's forty-fifth to forty-eighth messages
(`maintainer_decisions_2027-01-01.md` on the plan branch), updates 95 to
98. No binding night is authorized. Shared mode, one R job at a time.

- Runner corrections A, B, C: DONE and independently CONFIRMED (update 97).
  Campaign `9e1553a27` on base `e6c34894a`; note
  `night/runner_correction_2027-01-01.md` (`ddd3aadfa`). `night.R` stays
  exactly as at `9e1553a27`; any further change returns to the maintainer.
  Never call `night.R` without a standalone `--dry-run` outside a window.
- Schur repeat, January 1, 22:00 to 22:30, ONE attempt, authorized
  (forty-fifth message): sheet `night/rehearsal_schur_2027-01-01.csv`,
  launch line and before/after list in `night/rehearsal_schur_2027-01-01.md`
  (campaign `ddd3aadfa`), report
  `E:/ledgr-tmp/night-prep/rehearsal-schur-2027-01-01/run-1`. Dry run on the
  quiet host between 21:20 and 21:50 (new dry folder; `dry-1` is used);
  opens only by the coordinator's numbered update. Any failure returns to
  the maintainer.
- Night 1 readiness: `night/night1_readiness_2027-01-01.md` (audit
  `58a712f3a`). The memory record is not ready and moves to the reserve
  night (thirty-third message, decision 2); prepare it only after the
  night 1 items. Night 1 without it: 244 to 257 minutes; sheet copy
  `night/night1_no_memory.csv` in the campaign worktree (not yet
  committed).
- Verified-opening pair: the registered content rule refused the real
  private pair (`night/verified_open_registry_2027-01-01.md`, audit
  `4b804ac6e`): the product generates `fact_id` and `set_id` differently in
  the two store formats. The maintainer approved a bounded correction
  (forty-eighth message): `fact_id` out of lifetime, membership and
  corporate actions only; membership sets without `set_id`; a member's list
  compared by its four content fields; missing, NULL, ambiguous links and
  identical-looking lists refused; trading status and public fixtures as
  before; no store rebuild. One Codex session is RUNNING (session
  `01a2ceb9`, brief `E:/ledgr-tmp/night-prep/vo-rule-v2/brief.md`, draft
  side only). Then: review, commit, send the commit with its base to the
  coordinator, who runs the one confirmation; only after the verdict copy
  the draft to `dev/bench/timing/protocols/ws9-verified-open-1/`, rerun the
  real preflight and write the registry with digests. Any finding returns
  to the maintainer.
- Registry material (local, private folder, never committed):
  `E:/ledgr-data/reference/v0.3.0-verified-open-1/` with `public-134/`,
  `public-137-standin-5bec69a3/` (keep; no rebuild) and
  `registry_before_digest.csv` (eight rows, no digests for the private
  rows). A preflight costs about 20 seconds. Scratch scripts:
  `make_vo_registry.R`, `vo_sections.R`, `vo_fields.R`,
  `vo_sections_noids.R`, `vo_v2_check.R` (all print aggregates only).
- Stand-in `ac9083936`: worktree `ws3-standin-ac908`, library
  `ws3-ws9-env/lib-ac908393`. Cut 43 cell exercise on it running
  (`E:/ledgr-tmp/night-prep/standin-ac908393/`); then the label check
  against the calibration record and the B-row two-arm exercise
  (`tools/run_workloads.R`, protocol `ws3-integrated-1`, `first=` the
  DuckDB 2.0.0 pin, a fresh `sidecar=` folder per arm).
- Owed to the coordinator by 14:00: the overnight alternatives table
  (drafted: `night/overnight_alternatives_2027-01-01.md`, not yet
  committed). Then night 2 items (update 96, item 4).
- Dependency floors (Cut 73) enter the candidate; none of my pinned
  libraries holds codetools, DBI, digest, rlang, tibble or cpp11.

## State at 22:17, 2026-12-31 (superseded where the section above differs)

Both of tonight's windows are USED. Do not rerun either.

- Observer control attempt (update 92): PASSED on its one attempt,
  21:30:23 to 21:30:30. `CONTROLS_COMPLETED`, driver exit 0, qualification
  exit 0, `SYNTHETIC PASS 24`, no survivor, plan and affinity restored.
  Record `E:/ledgr-tmp/h1-controls-2/run-1` (keep unchanged). This opens
  the H1 complete memory command (still owed).
- Rehearsal (update 93, never evidence): one launch, 22:00:15 to 22:16:42,
  runner exit 0, report
  `E:/ledgr-tmp/night-prep/rehearsal-2026-12-31/run-1`. Real minutes
  against estimate: verified_open_v2 1.9 / 8 pass; schur_fold stopped at
  4.5 / 12 (slot 15 of 32, exit 9, "STOPPED: process memory unreadable");
  reads 7.8 / 30 pass (108 commands); walk_forward 1.2 / 20 pass;
  reconstruction_peak 0.8 / 20 pass. Total 16.5 against 90. Overhead 16
  seconds in all. No row unreached. Host restored (checked by hand).
- Two runner findings, nothing changed tonight, both need a decision:
  1. Guard race (`night.R` line 253): a child that exits between the
     process listing and its memory reading stops the row. Reading not yet
     proven; the stop fell on a slot boundary. Every harness row with many
     short processes runs this risk on a binding night.
  2. `night.R` ignores an unknown argument. My launcher
     (scratchpad `rehearsal-launch.ps1`) joined `--dry-run,--now=...` into
     one argument, so two intended dry runs (21:31:52, 21:54:24) ran live.
     The closed-hours rule refused both before the window (reports
     `dry-launcher-1`, `dry-launcher-2`). Also: the runner exits 0 when a
     row is guard-stopped; the verdict is only in `steps.csv`.
- Findings delivered 22:28 (`55eb897f5`):
  `night/rehearsal_findings_2026-12-31.md` and the probe
  `night/guard_probe.R`. The false stop is proven as a mechanism; the
  listing costs 4.4 s of kernel time per sample; three corrections (A
  cheap listing, B drop ended processes, C refuse unknown arguments) are
  proposed, NOT implemented. The coordinator takes one request to the
  maintainer. Change no runner file before his decision. My
  recommendation: no binding night on the present runner.
- A dry run counts only if `actions.csv` says "dry-run". Launch a night
  with the line from the sheet document, not with the scratch launcher.

## State at 13:07, 2026-12-31 (superseded where the section above differs)

TONIGHT, both approved by the maintainer (thirty-sixth message, plan
`2933bd9c4`); each starts only after the coordinator's numbered update is
read on the plan branch; quiet from 21:20; ready check with the
coordinator at 21:20 (observer source hashes, process list, plan, disk).

1. 21:30 to 21:45, observer control attempt, ONE attempt. Command in the
   12:35 section below. Before: no R, Rterm, ark, Quarto, deno process, no
   container. After: plan, a fresh process's affinity, Python/R/ping
   processes, status file; hand back label and exit code. Any failure goes
   to the maintainer.
2. 22:00, rehearsal (never evidence), worktree `ws3-ws9-rehearsal`, branch
   `rehearsal/ws3-ws9-2026-12-31` at `c9672da45`. Launch line, settings,
   stops and the start-time table are in
   `night/rehearsal_2026-12-31.md`: full sheet if launched by 22:00, four
   rows by 22:40, three rows by 23:20, later no launch; must end by 01:00;
   never kill the runner. Launch directly from the checkout root with no R
   parent; report folder new, below `E:/ledgr-tmp/night-prep`. Record per
   row: real elapsed time against estimate, overhead between rows, the arm
   installs inside the Schur row; afterwards restoration proof,
   `steps.csv`, and what it means for the budget (the maintainer asked for
   elapsed time, preparation overhead, remaining gaps, budget reading).

Done since 12:35:
- Wiring confirmed by the coordinator (`1e13208e7`); five successive-point
  reads restored (`c35709da1`, 108 commands, whole row 5.2 min).
- Registration: three night-1 protocols copied unchanged to
  `dev/bench/timing/protocols` (`15538bc42`), confirmed, merged into the
  campaign branch (`142035746`, pre-launch line `24d30044e`). Drafts and
  registered copies must stay equal (four drivers read the drafts).
- Private round (option B) delivered at `2ff9c5a20`
  (`night/measure_private/`, `night/private_port_report.md`); the
  coordinator's confirmation is running; do not touch those files or wire
  the private rows before it reports.
- Comparator's private store in the old format: BUILT and checked,
  `ledgr-v0.3.0-long-be7c1d87-1` under the private adapter folder (schema
  134; content equal to the reference on 25 keys; note beside the store).
  Libraries: `E:/ledgr-tmp/night-prep/libs/lib-be7c1d87` and
  `ws3-ws9-env/lib-research-be7c1d87-preport` (adapter from before the
  port; the ported adapter does not run on that build). Scripts in my
  scratchpad: `install_adapter.R`, `build_base_long.R`.
- Final candidate moves (display changes for WS136): night 1 more likely
  January 4.

Added 13:33: the private set is confirmed at `2ff9c5a20` (frozen; any
change needs the maintainer). The three private rows are wired to it
(campaign `3731fffed`, report section "Private rows"); night 2 sums to
334. Private reads results are read only through
`night/read_private_clocks.R` (screened clock files); the counts
statements table is never opened. Finding, not changed: the guarded
launch's backstop timeout is given in milliseconds to a function that
takes seconds; inner limits above 35 minutes fail on Windows, large
private slots are booked at 30; a real slot over 30 minutes would be
stopped (price at the private rehearsal; a one-token fix would be the
maintainer's). Rehearsal sheets for a late start are on the rehearsal
branch (`c9672da45`).

Owed tomorrow, shared mode: the verified-opening registry (protocol's
columns with content digest, both arms; public cells via
`dev/bench/cut57/build-public.R` once per build; candidate-format stores
after the final commit) and one standalone preflight to price it; the
smallest way and price for the R6 and R7 daytime counts; wiring of the
three private rows and my preparation script after the private set is
confirmed; the rehearsal findings for the next checkpoint.

## State at 12:35, 2026-12-31 (superseded where the section above differs)

- Maintainer decisions today (plan branch, thirtieth to thirty-fourth
  messages): option B for the private drivers; observer driver accepted at
  `54c909196`, one qualification trial and one 15-minute attempt
  authorized; budget decisions 2 to 6 settled (3: non-workspace deferrals
  to Horizon; 4: workspace amendment, installed in obligation 24 and Q11
  at `1e9b93f2c`; 5: noise margin option B with "difference within the
  measurement resolution"; 6: fold-only `t_engine` clock). Night 1 first.
  No night authorized.
- Qualification trial: USED (one authorized). Finished, exit 0, 5.8 s,
  nothing left alive; record `E:/ledgr-tmp/h1-trial/run-1/`. Do not rerun.
- Observer attempt: READY, waits for the maintainer's host confirmation
  and the coordinator's numbered update. Command: `powershell -NoProfile
  -ExecutionPolicy Bypass -File E:/ledgr-tmp/h1-prep/run-controls.ps1
  -Source <private checkout>/experiments/v0_2_2-reference -Record
  E:/ledgr-tmp/h1-controls-2/run-1` (driver pinned from `54c909196`; the
  source is the main private checkout, as yesterday: 11 of 11 frozen
  hashes equal). Before launching: no R, Rterm, ark, Quarto, deno process
  and no container, or the driver's host screen refuses and the record
  location is used up. After: plan, affinity, leftover Python/R/ping.
  Any failure returns to the maintainer; no second attempt.
- Campaign branch at `5c2a17ca7`: wiring first correction round
  (`1e13208e7`: verified-opening rows on the registered folder, reads row
  trimmed to 103 commands, `night/scope_table.md` with six MISSING items,
  pre-launch list in `night/wiring_report.md`); start-up rows removed
  under decision 3 (night 2 = 334 in the sheet, 366 with additions).
  Coordinator confirms the changed points.
- Private round (option B): brief `night/codex_task_prep_39.md` committed,
  NOT started; order is night 1 first. Start only with a slot.
- Sent to the coordinator at 12:34: night-1 steps runnable today and the
  proposal for tonight's partial rehearsal (needs the maintainer's
  separate approval; nothing starts before). Blocking unknown: the path
  of the Cut 57 input registry (`CUT33_INPUTS`) for the verified-opening
  rows.

## State at 11:55, 2026-12-31 (superseded where the section above differs)

- Calibration record: recomputed independently by the coordinator, holds
  with limits (plan `e5b4b81e5`). Done.
- Observer driver: simplified at `54c909196` (single wait, guarded
  inspection after the end); my real-process exercise passed 13 variants
  (`night/observer_driver_simplification.md`). Coordinator's confirmation:
  sound after corrections, two findings it recommends leaving; waits for
  the maintainer, as does my question whether I may run `qualify.py` once
  untimed in shared mode (its duration against the 870-second deadline is
  unknown; it never ran to its end on this host). No attempt before both.
- Campaign branch `audit/ws3-ws9-campaign` at `ac213f4a0`: seven closed
  preparation branches merged by hand; merged-helper defect resolved
  (`487901819`, three inventories pass `verify_digest = FALSE`); public
  rows wired (briefs 36, `night/wiring_report.md`); night 2 sums to 340;
  my end-to-end trials of the three script rows passed (reads 137
  commands 6.3 min, reconstruction 0.6, walk-forward 1.3; outputs
  `E:/ledgr-tmp/night-prep/trial-reads-1/`, runner in my scratchpad
  `row_trial.R`). Coordinator's independent check of the public sheet is
  running: leave sheet and drivers unchanged until it reports. Owed after
  it: one sentence in the report that the morning report must not mark
  the three script rows accepted before the checker replay has passed.
- Operator-held-input drivers (`prep/ws3-external-input`, `6e6f9ed68`,
  fourth round confirmed): NOT mergeable as confirmed. The set lacks five
  later rounds of its sources (`c2a996ea5`, `5ab286e6b`, `6873bf9f4`,
  `8edc50d14`, `0a28bd0df`) and differs on input contract and timed work
  (`night/merge_report_37.md`; partial merge saved in
  `E:/ledgr-tmp/night-prep/37/partial-merge/`). With the maintainer:
  option B (private set in its own folder, each later-round finding ported
  or stated as not applicable, no clock moves). All private rows pending;
  no real input. Preparation script (mine, unwritten): both private
  descriptors need `run_id`; the reference run is launched from the
  study's own universe definition (a membership rule), a membership-
  universe run, zero cost model.
- Budget correction: `night/budget_correction_2026-12-31.md` (no booked
  figure changes; three rows far below, four items unpriced).
- No Codex session active. Sessions today: observer `01a2cb84-…`, wiring
  `01a2cb8d-…` (resumed once), merge `01a2cbaa-…`.

## State at 01:40, 2026-12-31 (superseded where the section above differs)

- Calibration: DONE. One attempt in the exclusive period of updates 73
  and 74, 00:25:34 to 01:37:04, valid, driver exit 0, host restored and
  checked by hand. Record `night/baseline_calibration_2026-12-31.md`
  (`2c61d20b0`); raw record local in `E:/ledgr-tmp/ws3-ws9-cut64-base/`,
  keep unchanged. Owed before any use as a baseline: the coordinator's
  independent recomputation from `raw.csv` (morning, Sol). The 70 minutes
  stay off night 1 (budget paper text changed).
- Observer driver: authorized by the twenty-sixth message (remove the
  sampling, single bounded wait, guarded inspection after the end,
  real-process exercise in shared mode, focused confirmation, then one new
  15-minute attempt in a separate record location). Needs a Codex slot
  from the coordinator at the morning checkpoint (Sol medium, mine).
- No Codex session active; none before the morning checkpoint.

## State at 22:00, 2026-12-30 (superseded where the section above differs)

- Observer controls: one attempt made 21:32, INVALID through a driver
  defect (sampler crashed on a real process after two seconds); plan
  restored and verified; record `night/observer_controls_attempt_1.md`;
  no verdict on the observer; correction of the driver (remove the
  sampler, one guarded snapshot after the end) and any new attempt wait
  for the maintainer. A sibling record bars a rerun of the old driver.
- Calibration: driver confirmed at `cbef7846d` (no sampling during the
  measurement); precheck clean at 21:12 with digest `BFC9FB06...EC8A`;
  NOT booked: opens only on the maintainer's word and the coordinator's
  numbered update, 90 minutes; rerun the precheck (38 seconds) if it
  moves to another day and pass the new digest; keep the declaration
  checkout's `declare.R` and `record_labels.R`, the dependency library and
  Git configuration unchanged until then. Working copy of the driver on
  the scratch volume is regenerated from the commit.
- Reads: fifth round not confirmed on one point (the manifest's readers
  do not verify the digest); a sixth round goes to the maintainer with the
  morning checkpoint. Outside-input drivers: third round at `040b01814`,
  confirmation on December 31.
- No Codex session active; the coordinator runs a two-hour unattended
  qualification script in shared mode until about midnight.

## State at 21:07, 2026-12-30 (superseded where the section above differs; supersedes everything below where they differ)

**Codex resource policy until the reset on January 6, 02:48 Vienna**
(maintainer's twenty-second message, plan `0115ad10f`; `coordination.md`
item 13): at most three concurrently active Codex sessions across the whole
release, assigned by the release coordinator (one standing slot is
WS3/WS9's); a shared daily budget in percentage points of the weekly
allowance; launch nothing without a slot; narrow briefs, one file where
possible, witnesses for the named finding only; do not move execution work
back to Claude. Model policy as in the sixteenth message.

No Codex session of WS3/WS9 is active.

| Piece | Tip | State |
| --- | --- | --- |
| Short books | `prep/ws3-short-books` `2689655d2` | closed |
| Dispatcher, first/forced/warm opening | `prep/ws9-v2-common` `5ab286e6b` | closed |
| Grids | `prep/ws3-grids` `dbb6430aa` | closed with a stated limit |
| Verified opening | `prep/ws9-verified-open` `055dd76c0` | closed; procedure: a fresh preflight before every authorized attempt, no automatic retry |
| Cut 56 port | `prep/ws3-cut56-digest` `3b552e05b` | closed without a fourth round; window wiring owed (pre-window archive check per build) |
| Reads, walk-forward, reconstruction | `prep/ws3-reads-wf` `0a28bd0df` | fifth and last round in confirmation |
| Outside-input drivers | `prep/ws3-external-input` `040b01814` | third and last round; confirmation booked for December 31; no real input before it passes; their whole output tree is private and no agent reads it, only the aggregate file and console labels |
| Budget paper | audit `aba3c4846` | sound; goes to the maintainer with the freeze paper |
| Parity, task 34 | audit `d6194603c` | confirmed: 363 of 499 columns attributed (35 conditional), 116 compound columns open, 20 unavailable; both original union sweeps refused at admission (Cut 52); posting-order and seed changes are owned (Cut 57, Cut 54) and need a compatibility disclosure |
| Record reuse | audit `09f71441d` (`night/record_reuse_table.md`, `record_declarations.md`, `declare.R`) | table confirmed; calibration declaration accepted by the maintainer with limits, for calibration A only |
| Representativeness | campaign `0eff54940` | closed; Horizon text installed under H007 on integration `3a828915a` |
| Calibration driver | audit `7ddca2181`, `cut43_gate/run-aa.ps1` | NOT to be run: it samples the process table every 50 ms while the runner lives; the change (one enumeration at the minute-85 stop only) waits for the maintainer |
| Observer control driver | audit `0e5b41e6e`, `night/run-controls.ps1` | one narrowed change (rows with unreadable fields) waits for the maintainer |

The working copy of the calibration driver on the scratch volume is older
than the committed one: regenerate it from the committed file (replace
`<home>`) before any run.

Calibration, when its driver is confirmed: slot of 90 minutes by the
coordinator's numbered update; first `-Precheck` in shared mode, read the
CSV, give the coordinator its digest; then the window run with
`-PrecheckSha256`; a timeout, incomplete attempt or failed restoration is
recorded and referred, no retry. Observer controls: 15 minutes, own
numbered update, after its driver confirms.

Queue, each needing a slot: the observer driver's change if authorized;
night-sheet wiring for the closed steps (after the reads and outside-input
confirmations); merges of confirmed branches by hand. Parked unless
commissioned: the 116 compound parity columns; the two uncommissioned
parity groups. Still mine and unwritten: the operator's private
preparation script.

## State at 15:45, 2026-12-30: paused, host with the maintainer

The maintainer took the host for audio work for a few hours. Nothing of
WS3/WS9 runs. Start nothing until he says the host is free. Where this
section and the tables further down differ, this section is newer.

Decisions received this afternoon directly by WS3/WS9 (verbatim record on
the plan branch pending with the release coordinator): one bounded third
correction round per draft, fixing what ordinary execution can produce and
stating hand-edit cases as limits; verified opening keeps Cut 57's traced
clock, large cell report-only; a 15-minute exclusive slot for the memory
observer's synthetic controls (coordinator schedules); two further Cut 56
provenance values accepted as pinned; parity: 499 columns and two union
sweeps commissioned; record reuse under D5 resolved per record before
measurement; a bounded representativeness assessment of the
verified-opening cost with a Horizon record.

Closed: short books (`prep/ws3-short-books` `2689655d2`), dispatcher
(`prep/ws9-v2-common` `5ab286e6b`), grids with a stated limit
(`prep/ws3-grids` `dbb6430aa`), budget paper sound (`aba3c4846`).

Resume when the host is free (sessions stopped mid-work, uncommitted
changes in their worktrees; resume with `codex exec resume --all <id>`):

| Work | Session | Worktree | Check file to work from |
| --- | --- | --- | --- |
| Outside-input drivers, first correction round (console leaks first) | `01a2c71f-c642-7b70-8941-802ff297651a` | `prep-extin` | `brief33_check_codex.md` |
| Representativeness, second round | `01a2c750-1d93-7823-af57-08ffe4d63967` | `ws3-ws9-campaign` | `representativeness_confirm_codex.md` |
| Two visible parity differences (10.5 against 21; 0 against -5) | fresh session, prompt in the session log of 15:36 | `ws3-ws9-campaign` | writes `parity/two_visible_differences.md` |
| Declarations, second round | `01a2c74c-cd4b-7f93-aaa0-e825ee274d9a` | `ws3-ws9` | `declarations_confirm_codex.md` |

Waiting for the maintainer, start none: a fourth round for reads (a
warning while reading a result is a refusal); a third for the Cut 56 port
(archive member list against the commit's tree); a fourth for verified
opening (receipt as a statement about files, checked by stat); explicit
acceptance of the limit that the loaded native binary is not hashed.

Parity as committed (`c13754300`): 355 of 499 columns attributed, 124
observed and not attributed, 20 unavailable; both original union sweeps
refused at admission on the integrated tree (Cut 52 LDG-3377). The
coordinator's check 9 was interrupted and restarts with the host.

Codex model choice for new delegations (maintainer's sixteenth message,
plan `fa0e88a4e`, read it): default GPT-6.2 Sol at medium reasoning
(`-m gpt-6.2-sol --effort medium`) for driver corrections, bounded
investigations and documents; GPT-6.3 Astra high for residual parity
attribution needing economic reasoning, methodology and substantive
reviews; Sol low for routine verification and reconciliation; Luna low for
mechanical edits, test runs and inventories. Start with the cheapest
suitable model, escalate one tier on real complexity or when a finding may
touch economic correctness, persistence, reproducibility or release
integrity. A model change does not reset a correction counter; no review is
weakened; no silent fallback to Astra high; running sessions are not
interrupted to change model. For the four resumptions above: the two
visible parity differences on Astra high, the other three on Sol medium.

Not yet done and mine: the operator's private preparation script; the
driver for the observer's control slot; adding the declaration capture and
the checker exit statuses to the calibration driver; the calibration
itself (needs M1's hand-back, the host and the coordinator's message).
No real input goes through the outside-input drivers until their
confirmation passes.

## Role and limits

Technical owner of WS3 (integrated performance and parity), WS9 (memory and
worker budgets) and the campaign preparation for ledgr v0.3.0. The release
coordinator owns the release and integration; the maintainer decides
method, scope, gates, every exclusive window and every overnight run.

- Authority: prepare, delegate, review, recommend. Not: accept a gate miss,
  relax parity, start a measurement window, start a third correction round,
  change product code under `R/`, `src/`, `tests/` outside an accepted cut.
- A decision relayed by the coordinator is checked against the pushed
  record before acting: branch `plan/release-v0.3.0`,
  `dev/release/v0.3.0/maintainer_decisions_2026-12-30.md` (messages 1 to 15)
  and `maintainer_instruction_campaign_deferrals.md`. Those two files are
  the accepted decisions; read them, do not rely on this summary.
- Machine: serial work, one R process of your own, no power-plan or
  affinity change outside a window the maintainer authorized, no stopping
  of other sessions' processes.
- Private side: no path containing `ledgr-research` and nothing under
  `E:/ledgr-data` in any delegated session. Private work for Codex only on
  an isolated plain copy of allow-listed files that WS3/WS9 screened
  (fifteenth message, section 1). Real-data runs stay with WS3/WS9;
  aggregates only. Private window dates and identity hashes are never
  quoted.
- Commands: `Rscript <script> <args>`, plain single `git -C <dir>` calls,
  `git commit --only <paths>`, `git push origin <branch>:<branch>`; no
  force-push. No user-naming path in committed files.
- Failed preliminary check, invalid attempt or gate miss returns to the
  maintainer; no automatic retry.

## Records

| What | Where |
| --- | --- |
| Checkpoints, briefs, parity, budget, gate records | `audit/ws3-ws9-v0.3.0`, `dev/audit/ws3_ws9/` (`checkpoint_2026-12-30.md`, `night/`, `parity/`, `cut43_gate/session_2/`) |
| Night sheets, protocol drafts, shared economic check | `audit/ws3-ws9-campaign` (`night/night1.csv`, `night2.csv`, `protocol_draft/`, `night/reuse_inventory.md`) |
| Campaign scope | `night/campaign_minimum.md` rev 3, `night/measurement_decisions.md` rev 4 |
| Budget and amendment for the maintainer (due 2026-12-31) | `night/budget_2026-12-31.md`, `budget_working.md`, `budget_amendment_references.md`, `budget_blocks.csv` |
| Independent check reports | coordinator's scratchpad, named in its messages |
| Builds | product candidate `1c07054f8`; integrated tree `5bec69a3e`; earlier parity build `40343f75`; pin `7f65733f`; v0.2.2 `7539be45` |
| Installed libraries | `<home>/ledgr-wt/ws3-ws9-env/`, `E:/ledgr-tmp/night-prep/libs/` |

## Preparation branches (one worktree each, `prep-*`)

| Branch | Tip | State |
| --- | --- | --- |
| `prep/ws9-v2-common` (dispatcher, V2) | `0499e6f46` | confirmed with notes; two residual gaps; third round waits for the maintainer |
| `prep/ws9-schur` | `a4fddb4d6` | confirmed with notes |
| `prep/ws3-cut56-digest` | `0e9ade4ca` | decision approved (labels only); port running, brief `night/codex_task_prep_32.md` |
| `prep/ws3-short-books` | `e063fcce6` | in confirmation |
| `prep/ws3-grids` | `11db3d0d3` | second correction round in confirmation; a failure goes to the maintainer |
| `prep/ws3-reads-wf` | `3fd98065b` | second confirmation failed; third round waits for the maintainer |
| `prep/ws9-verified-open` | `55d0c3c90` | first-check finding 1 applied; in confirmation; clock question with the maintainer |
| `prep/ws3-external-input` (worktree `prep-extin`) | merge `ee63f6d06` | task 33 running: the public drivers accept one operator-held input file, so the private steps need no private code in Codex |
| `audit/ws3-ws9-campaign` | `963097674` | shared check with type guard; survey `night/private_input_interface.md` |

None of these is merged into the audit branch yet. Merge only confirmed
branches, campaign branch first.

## Delegated Codex sessions

Launch: `codex exec -m gpt-6.1-sol --effort high -s workspace-write
--add-dir E:/ledgr-tmp -C <worktree> "<prompt>" < /dev/null`; resume with
`codex exec resume [--all] <id> -m gpt-6.1-sol --effort high "<prompt>"`.
After every launch confirm the workdir and first `exec` lines; after every
end search the log for the two forbidden paths, then commit and push.

| Work | Session id | Worktree |
| --- | --- | --- |
| Parity task 31 (five authorized investigations, pricing of the rest) | `01a2c61f-b83f-7863-aba8-90fbc1ea04e2` | `ws3-ws9` |
| Budget paper, second correction round | `01a2c6e7-1ba7-73d3-8d14-b1eecad6cf02` | `ws3-ws9` |
| Verified opening, first-check correction | `01a2c6fa-7ae6-7bc2-ba11-691f474d9e20` | `prep-open` |
| Short books, helper pin | `01a2c6c6-2698-72a0-9ee9-b8f56ff3383f` | `prep-short` |
| Grids | `01a2c6c6-26db-7bb3-bc83-2785c85ff878` | `prep-grids` |
| Shared check | `01a2c6aa-3844-7531-b29b-51d64c5bccf9` | `ws3-ws9-campaign` |
| Cut 56 port (task 32) | `01a2c718-2e88-7ae0-987e-90d1f269a1e6` | `prep-cut56` |
| Outside input for the drivers (task 33) | see the head of its log | `prep-extin` |

Every draft so far had holes its own planted-defect tests missed: each one
gets an independent check commissioned by the coordinator before it counts.

## Open findings

- Parity (`parity/maintainer_table.md`, `direct_comparisons.md`,
  `integrated_comparison.md`): task 31 is done
  (`parity/targeted_investigations.md` with my reviewer's note): the 139
  downstream walk-forward values, the 54 seed fields, the remaining K83
  values, the K3/K4 reader rule and the candidate labels are attributed;
  an independent check is owed. The four larger groups are priced, not
  investigated (`parity/remaining_pricing.md`); starting any of them needs
  the maintainer. The comparison on the release candidate stays owed.
- Gate: session 2 missed two history-read gates (1.1737, 1.1303 against
  1.05), accepted once for `1c07054f8` inside 1.24 and 1.16; from Cut 64 on
  the 1.05 limits apply unchanged.
- H1 private memory record: least ready night-1 step; adapter and report in
  `E:/ledgr-tmp/h1-prep/`; synthetic controls need a run outside a sandbox.

## Unpublished local state

- `E:/ledgr-tmp/ws3-ws9-cut64-base/run-aa.ps1`: prepared driver for the
  A/A calibration (usage in its header).
- Worktree `research-campaign` (private repository, local branch, nothing
  committed): must not be given to Codex again; superseded by the
  isolated-copy rule. The isolated copy is not built yet.

## Waiting for the maintainer

1. Third correction round for the reads step and for the dispatcher.
2. Verified-opening clock: traced as in Cut 57 (recommended) or unwrapped.
3. A fifteen-minute exclusive slot for the observer's synthetic controls.
4. Budget paper and consolidated amendment (until accepted, all existing
   obligations stay in force).
5. Host word for the A/A calibration.

## Next actions and their conditions

| Action | Condition |
| --- | --- |
| Collect each ending session: log check, commit, push, tell the coordinator the commit | none |
| Review task 31 results; an unowned difference stops and goes to the maintainer | none |
| Review the corrected budget paper once; coordinator adds the freeze paragraph | none |
| Build and screen the isolated private copy, then a fresh Codex session on synthetic inputs | authorized (fifteenth message) |
| A/A calibration, once, about 70 min, on `1c07054f8` | only after the coordinator's message: M1 hand-back, maintainer's host word, numbered announcement (eleventh message); stop own sessions first; restore Balanced on every exit |
| Any third correction round, the observer control run | only after the maintainer's answer |
| Either campaign night | separate maintainer go-ahead each |

## Takeover prompt

> You take over the WS3/WS9 role for ledgr v0.3.0 because the previous
> agent is unavailable. Work in `<home>/ledgr-wt/ws3-ws9`. Read, in this
> order: `dev/audit/ws3_ws9/handover.md`; then
> `git show origin/plan/release-v0.3.0:dev/release/v0.3.0/coordination.md`;
> then the two maintainer decision files named in the handover; then
> `dev/audit/ws3_ws9/checkpoint_2026-12-30.md`. Do not read further until a
> task needs it. You may: collect and commit the delegated sessions listed,
> review their results, keep the handover current, and report commits to
> the release coordinator. You may not: start any measurement window,
> change the power plan, touch any path containing `ledgr-research` or
> under `E:/ledgr-data`, start a third correction round, relax or
> reinterpret a gate or parity requirement, or act on a relayed decision
> you have not found in the pushed record. Anything outside the "Next
> actions" table goes to the coordinator first. Report briefly, by commit.
