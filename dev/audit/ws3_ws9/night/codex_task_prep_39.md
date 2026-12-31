# Codex task, preparation 39: the private driver set, with the five later rounds

Role: task brief for one session in the checkout `ws3-ws9-campaign`. Do
not commit. One bounded round; an independent confirmation follows and
will walk your finding list.

**Path rule for every command:** open, list or search nothing in any path
containing `ledgr-research` and nothing under `E:/ledgr-data`. The rule
binds your commands and must not be built into any tool. Scratch:
`E:/ledgr-tmp/night-prep/39`. Synthetic stand-ins only; no operator-held
input exists for you.

**Host rule:** shared machine; serial; smallest shapes; no power-plan or
affinity change; all runs together under 20 minutes.

**Frozen:** nothing under `dev/bench/timing/`; nothing under
`night/measure/` (the public driver set, confirmed and wired).

## Authority

The maintainer's thirty-second message (2026-12-31): "Retain the two
driver sets side by side for v0.3.0. Authorize one bounded Sol
implementation round incorporating the five previously authorized
corrections into the private set, followed by one independent
confirmation. Preserve the universe-definition check and all existing
private-data safeguards. Leave broader consolidation to the v0.3.x
benchmark infrastructure initiative."

## What exists

- The operator-held-input drivers, confirmed through four rounds, on
  branch `prep/ws3-external-input` at `6e6f9ed68`: `night/measure/`
  (`common.R`, `grids.R`, `grid-phases.R`, `reads.R`, `read-counts.R`,
  `reconstruction-peak.R`, `walk-forward.R`, `aggregate-33.R`),
  `night/prepare-33.R`, `night/codex_report_prep_33.md`.
- That set was copied from its sources before five later rounds, which it
  lacks: grid step third round `c2a996ea5`; dispatcher third round
  `5ab286e6b`; reads family third, fourth and fifth rounds `6873bf9f4`,
  `8edc50d14`, `0a28bd0df`. All five are in this checkout's public set.
- A text merge of the two sets was tried and aborted
  (`night/merge_report_37.md`). Its working tree is saved in
  `E:/ledgr-tmp/night-prep/37/partial-merge/`: nine hunks carry both
  effects, five are open because the sets differ on the input contract and
  on the timed work.

## Task

1. Create the private set as its own folder `night/measure_private/` from
   `6e6f9ed68` (use `git show prep/ws3-external-input:<path>` to read the
   files), with `prepare-33.R` beside it as `night/prepare_private.R`. The
   only edits at this step are the paths by which the files find each
   other. The private set keeps its own input contract (one descriptor,
   experiment path, no inline callback) and its own timed work (verified
   copy of the presealed store). Where the saved partial merge left a hunk
   open, the private set keeps what it had.
2. Write the finding list first, in `night/private_port_report.md`: for
   each of the five commits, every finding it corrected (read the commit
   message and its diff), one line each: ported, with file and function;
   or not applicable to operator-held inputs, with the reason. Not
   applicable is right only when the corrected defect cannot occur in the
   private set (for example, a correction to ingestion and sealing inside
   a clock has no object where the store is presealed). When unsure, port.
3. Port the applicable ones. The saved partial merge already carries nine
   of them (result digest at publication and at checks, a warning while
   reading is a refusal, beside the input binding); use it as the starting
   point, not as the answer.
4. No clock moves. For every clock in the private set, the lines between
   its start and its stop are the same as at `6e6f9ed68`. Show it: a table
   of clock, file, and "unchanged" or the exact difference.
5. Keep the universe check (`measure_universe`, `grid_qualify_universe`:
   instrument list and membership rule against the reference run before
   any clock; a real descriptor without `run_id` refused) and every
   safeguard of `codex_report_prep_33.md` (logs only inside the designated
   output location, fixed console labels, no input value on the console).
6. Show it on synthetic stand-ins: the witnesses of
   `codex_report_prep_33.md` (intended definition passes; rule removed,
   other scope, different list, missing and unknown `run_id` refused, for
   walk-forward, grid, start-up and profile, before the first clock; no
   input value on any console); one witness per ported finding, taken from
   the round that introduced it where one exists; a result published by
   the private reads, counts, reconstruction and walk-forward carries its
   digest and a changed byte is refused at the check.

Add nothing else: no refactoring, no shared code with `night/measure/`, no
new helper beyond what a ported finding brings.

## Report

`night/private_port_report.md`, at most 90 lines, plain ASCII, no home
path (write `<home>/`): the finding list; the clock table; witness counts
with their printed labels; every safeguard of report 33 with where it
still sits; what you did not run. If something in this brief cannot be
done as written, stop and say so instead of working around it.
