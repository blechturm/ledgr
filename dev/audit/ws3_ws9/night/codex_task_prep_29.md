# Codex task, campaign preparation 29: first pass of the consolidated campaign budget

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A document task: you read records and write two
files. You run no R and no measurement. The WS3/WS9 agent reviews your
draft and owns every judgement in it; write so that each number can be
checked against its source.

## Who reads the result

The maintainer. He decides the two measurement nights, several open
questions and the freeze date from it. He wants plain words, the answer
first, short sentences, no internal vocabulary. Every campaign letter or
step name is explained the first time it appears.

## Sources. Read them; do not rely on this brief for a number.

In this checkout:
- `dev/audit/ws3_ws9/campaign_minimum.md` (sections 2, 3, 4, 6, 8, 9): the
  accepted two nights, their steps and minutes.
- `dev/audit/ws3_ws9/night/night1.csv`, `night2.csv`: which steps have a
  command and which say PENDING.
- `dev/audit/ws3_ws9/night/measurement_scope.md`,
  `measurement_decisions.md`: the steps' content, the open questions Q1 to
  Q17 and the priced additions.
- `dev/audit/ws3_ws9/obligations.md`: the obligation numbers.
- `dev/audit/ws3_ws9/cut43_gate/session_2/README.md`: what a 160-slot
  window actually took.
- `dev/audit/ws3_ws9/parity/integrated_comparison.md` and
  `integrated_review_answer.md`: the state of parity.

On other branches, read with `git show <branch>:<path>`:
- `audit/ws3-ws9-campaign`: `dev/audit/ws3_ws9/night/reuse_inventory.md`
  (with the reviewer's note at its top),
  `dev/audit/ws3_ws9/protocol_draft/corrections_answer.md`.
- `prep/ws9-v2-common`: `dev/audit/ws3_ws9/night/codex_report_prep_9.md`.
- `prep/ws9-schur`: `.../night/codex_report_prep_24.md`.
- `prep/ws3-cut56-digest`: `.../night/cut56_digest_difference.md`.
- `prep/ws3-short-books`: `.../night/codex_report_prep_26.md`.
- `prep/ws3-grids`: `.../night/codex_report_prep_27.md`, if the branch has
  it; if not, mark the grid rows "draft pending" and go on.
- `prep/ws3-reads-wf`: `.../night/codex_report_prep_28.md`.
- `origin/plan/release-v0.3.0`:
  `dev/release/v0.3.0/maintainer_decisions_2026-12-30.md` (his decisions
  of the day; the second, ninth, eleventh, twelfth and thirteenth messages
  concern this campaign) and `maintainer_decisions_campaign_revision4.md`.

Outside the repository, read-only: `E:/ledgr-tmp/h1-prep/h1_report.md`
(the state of the private memory record, step "H1"; it contains no private
values). Open nothing else under `E:/`.

## What to write

`dev/audit/ws3_ws9/night/budget_2026-12-31.md`, at most 130 lines, and
`dev/audit/ws3_ws9/night/budget_blocks.csv` with one row per block and the
same columns as the main table.

1. **The answer, in at most ten lines.** How many of the 17 night steps
   have a working command today; what the longest chain to each night is;
   the earliest night on which night 1 and night 2 can run if the
   remaining preparation is done in parallel sessions, and if it is done
   one block after another; what that means for a freeze on January 4 to
   5. Say plainly if a date cannot be supported.
2. **One table, one row per block** (each step of the two nights, then the
   additions the decisions file prices, then the wider scope the inventory
   lists). Columns:
   - block, in plain words, with its step name;
   - needed for the two accepted nights, or wider scope;
   - state today: command ready, draft written and rehearsed, draft
     written, nothing written; and whether the draft is reviewed;
   - remaining work in lines and in agent hours, with its basis;
   - exclusive minutes on the night, as booked, and as the rehearsal now
     suggests, with the rehearsal's own caveat;
   - rehearsal still needed, and whether it needs the machine alone;
   - the maintainer decision it waits for, if any;
   - what it depends on (another block, a private input, the candidate).
3. **Agent effort against elapsed time.** Two separate figures: total
   remaining hours of work across sessions, and the elapsed time of the
   longest dependency chain when independent blocks run in parallel. Name
   the chain.
4. **The calibration.** The same-build calibration window on the accepted
   Cut 64 base (about 70 minutes) was authorized for the evening of
   2026-12-30 as its own window. State night 1 with and without those 70
   minutes.
5. **Decisions he has in front of him**, one line each with what it blocks:
   the Schur fold clock, the Cut 56 replacement expectation, the A/A noise
   margin, who handles the private side after the incident of 2026-12-30,
   whether the private memory record (H1) stays on night 1 or moves to the
   reserve night, and any other decision the sources show as open.
6. **The figures that cannot be had without observing inside the package.**
   One table, one row per figure. The drafts report these: the isolated
   fold clock (Schur); proof reuse and rows decoded against rows used
   (readers); the feature-preparation part of the lifecycle clock; the
   reconstruction workspace; the commit-boundary interruption controls and
   the exclusive phase, transaction and checkpoint costs (short books);
   whatever the grid report adds. Columns: the figure; the accepted
   obligation that needs it (number and its words); what the release can
   and cannot claim without it; the place in the code; the smallest means;
   the two choices (a separate, untimed pass that traces named internal
   functions, or an exception to the obligation). Note that parity
   comparison 4 already observed workers by such tracing.
7. **What is not in this budget** and why: parity on the later release
   candidate, the PMwR rows in the bench, anything else the sources place
   outside.

## Rules

- Every number carries its basis in the same cell or a footnote: rehearsed
  (which report, which build, shared host), booked estimate (which file
  and line), Codex's planning estimate, or unknown. Unknown is written
  "unknown", never zero and never left out. Do not add up estimates of
  different kinds without saying so.
- Do not move a date, drop a step, shrink a repetition count or call a
  step unnecessary. Where a rehearsal suggests a different duration, show
  both.
- Dates: give durations and dependency chains, and derive dates only from
  them with the assumptions written out (hours of work per day, how many
  sessions in parallel, review time). The clock on this machine read
  2026-12-30 13:20 when this brief was written.
- No private value, no store path below `E:/ledgr-data/`, no user name.
- Do not commit. End with a closing report that lists every place where
  two sources disagreed and which you followed.
