# Codex task, preparation 38: first correction round on the night-sheet wiring

Role: task brief for the wiring session in the checkout `ws3-ws9-campaign`
(`ac213f4a0` plus three uncommitted files of mine: this brief,
`night/wiring_check_1.md`, `night/night_row_trial.R`). Do not commit.

**Path rule for every command:** open, list or search nothing in any path
containing `ledgr-research` and nothing under `E:/ledgr-data`. The rule
binds your commands and must not be built into any tool. Scratch:
`E:/ledgr-tmp/night-prep/38`.

**Host rule:** shared machine; serial; smallest shapes; no power-plan or
affinity change; all runs together under 15 minutes.

**Frozen:** nothing under `dev/bench/timing/`; no driver under
`night/measure/`. If a point below cannot be met without a driver change,
stop on that point and report it.

The independent check of the wiring is in `night/wiring_check_1.md` (NOT
SOUND, nine findings). Correct exactly the points below. Findings 6, 7 and
9 get one sentence each in the report as stated limits and no code.

## 1. Verified-opening rows (finding 2)

The calibration and comparison rows run the draft protocol folder while
the pair checker opens the registered one. Point the preflight, the runner
and both checkers of both rows at one and the same folder: the registered
path, as the `b_aa` and `b_compare` rows already do. The sheet runner's
preflight then reports that folder as missing until registration; that is
intended and goes into the pre-launch list. Show with the existing pair
self-test or a dry-run that the four mentions agree.

## 2. Start-up row (finding 4): no change

I ran the exact `worker_startup` command of `ac213f4a0` with
`night/night_row_trial.R` on the rehearsal's grid input, grid file and
one-worker reference: four commands, all exit 0. The command does name the
grid file. Do not edit the row. Say in the report that the row depends on
the files `synthetic_grids` leaves in the same report folder.

## 3. Scope table (finding 8)

Write `night/scope_table.md`: one line for every item of
`dev/audit/ws3_ws9/campaign_minimum.md` section 4 (rows A to J, each
numbered part and each count) and for every accepted addition. Columns:
item; where it is (wired row and command count, daytime plan, deferral
with the decision that covers it, or MISSING); source line. Read the
budget records with `git show origin/audit/ws3-ws9-v0.3.0:<path>` for
`dev/audit/ws3_ws9/night/budget_blocks.csv`, `budget_2026-12-31.md`,
`budget_amendment_references.md` and `budget_correction_2026-12-31.md`:
they say which items are daytime work, which are deferred under which open
or accepted decision, and which are accepted additions. Do not guess a
disposition: an item with no record is MISSING. The check names as neither
wired nor listed: proof and decode counts, held-out session, grid and
promotion counts, R6 accumulation, R7 batch cases, M7 payload counts,
eight-worker feasibility, the separate 1.10 growth companion. Find each.

Then trim the sheet to the accepted scope:

- Counts are "counts, no window" in section 4. Take the count commands
  out of the `reads` row and list them, as they are, in the scope table
  under daytime work.
- Identify the 20 reads the check calls extra (beyond R1, the stopped and
  no-action controls and the warm fill-heavy reads). If section 4 gives
  them to another row (the Cut 43 gate carries R2's full, point and
  history reads), remove them from `reads` and say so in the table.
- The second reconstruction size is an accepted addition (Q11), not an
  excess; mark it so. The combined rolling, extraction and promotion
  launches stay; state the difference from section 4's separate launches.
- Night 2's row order differs from the booked order (reconstruction ahead
  of F and E). Keep it only if the campaign-stop rule needs it; say which.

After trimming: `night_selftest.R --dry-run`, a dry-run of both sheets,
and the whole trimmed `reads` row once with `night/night_row_trial.R`
(library `<home>/ledgr-wt/ws3-ws9-env/lib-5bec69a3`, dependency library
`lib-duckdb-2.0.0` beside it; about five minutes).

## 4. Pre-launch list (findings 1, 3, 5)

A short section "Before a live run" in `night/wiring_report.md`: every
thing that must be filled in, registered or requalified before
`night.R` may run without `--dry-run`, in order. At least: the retained
candidate; protocol registration for each row that names a registered
folder; the pins to `5bec69a3` in the reads family and the Cut 56
references, which must move to the retained candidate; the Cut 43 row's
A/A record, which must be the one of 2026-12-31 on
`1c07054f87229dcc99bc8fdce5f94f2b55b6da3a` (find where the row or
`gates.R` takes the A/A record and say what has to be supplied); the
provisioned libraries and registries each placeholder needs; the PENDING
rows with what each waits for; the morning steps (read `steps.csv`,
because a campaign failure can leave the night's exit status at zero; the
checker replay with digest verification must pass before the three script
rows count as accepted). For each: what exactly changes (file and line or
setting name), and whether it changes confirmed code. Leave "who" and
"how long" as blank columns; I fill them.

## 5. Settings for trial starts

For each row that has never run end to end (`schur_fold`,
`verified_open_v2`, `short_book_split`, `synthetic_grids`, `b_aa`,
`b_compare`, `cut43_gate`, both verified-opening rows): the exact
`name=value` settings with which `night/night_row_trial.R` could start it
on synthetic input and rehearsal builds, or the one reason it cannot
(needs operator-held input, an unregistered protocol, a retained build).
Do not run them; I do.

## Report

Update `night/wiring_report.md` (the findings' dispositions in a short
section, the pre-launch list, the trial settings) and write
`night/scope_table.md`. Plain ASCII, no home path (write `<home>/`). If
something in this brief cannot be done as written, stop and say so.
