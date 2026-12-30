# Codex task, campaign preparation 33: one outside input for the public night drivers

Role: task brief for one Codex run in the checkout `prep-extin` (branch
`prep/ws3-external-input`: grids, reads and walk-forward, dispatcher and
campaign branch merged). Preparation only: nothing is a measurement result,
nothing is registered, no night sheet is edited.

**Path rule for every command:** open, list or search nothing in any path
containing `ledgr-research` and nothing under `E:/ledgr-data`. The rule
binds your commands. Do not build it into any tool.

## Why

Three night-2 steps run on a private licensed snapshot: the private grids,
the private 26-fold walk-forward and the real-input reads. The owner will
run them. The drivers under `dev/audit/ws3_ws9/night/measure/` build their
own synthetic inputs today. The survey
`dev/audit/ws3_ws9/night/private_input_interface.md` proposes one local
input file that every driver accepts by path. Read it first; it is the
specification, with the decisions below.

## What to build

1. **One input file, one code path.** The drivers take the input
   descriptor of the survey (lines 18 to 25) by path. The synthetic
   preparation writes the same shape and the drivers consume it the same
   way: no second branch for outside inputs. Witness: every synthetic work
   string and check result is unchanged from before your change.
2. **Fields** as the survey lists them, each only where a driver needs it.
   A missing or unknown field refuses by name. The experiment is a path to
   an RDS factory taking the verified snapshot and universe and returning a
   public `ledgr_experiment()`; grid by CSV path; folds and gap control by
   RDS path. The drivers reopen the sealed snapshot with verification,
   check root, universe and axis against the descriptor, and write only to
   fresh disposable copies. No driver builds or ingests an outside input.
3. **Keep the existing checks.** The grid reader's positive integer `n`,
   the trades-from-every-candidate check and the walk-forward rule stay; an
   outside input that does not satisfy one refuses with a named reason. Do
   not loosen a check to admit an input.
4. **Unequal schedule.** The private grid step is not rectangular (survey,
   first table row): the plan comes from expected-table rows.
5. **Booked limits.** Per-child time and memory limits and the build to
   test come from arguments or the expected table. The two-minute and
   2 GiB preparation defaults and the pinned rehearsal commit must not
   apply silently to an outside input: with an outside input and no stated
   limit, refuse.
6. **Quiet on outside inputs.** A descriptor field `outside = TRUE` marks
   an input whose contents must not reach the console. Then the console
   shows only fixed labels, counts, times and digests; R errors, warnings
   and messages of parent and children go to a log file next to the
   records and the console shows a fixed reason label. No instrument name,
   identifier, date, path or row value on the console. Records stay where
   the operator points them. Write a summary command that produces an
   aggregate-only CSV (cells, medians, counts, pass or refuse) and say in
   the report which files are safe to publish and which are not.

Leave alone: the H1 record, the sampler, reconstruction instrumentation,
and the open findings of the reads and dispatcher confirmations (a later
round owns them; do not touch those lines beyond what the input needs).

Size is a stop signal: if the change passes about 250 changed lines in
total, stop and report what is left.

## Rehearsal, untimed

Build a stand-in outside input with a preparation script of your own that
is not a driver (as the operator would): a public synthetic sealed
snapshot with a universe, window, features and strategy that differ from
the drivers' own fixture, non-zero fees, a ten-candidate grid and a
three-fold study. Run each of the three drivers once on it with
`outside = TRUE` on the installed integrated tree at
`../ws3-ws9-env/lib-5bec69a3`; scratch under `E:/ledgr-tmp/night-prep/33/`.
Then show refusals on copies: wrong root, a universe with one name
changed, an axis one pulse short, a missing field, a descriptor carrying a
builder callback, no stated limit, an expected-table row that does not
match the run, and an R error inside a child whose message contains an
instrument name (the console must not show it).

## What to produce

1. The changed drivers and the stand-in preparation script.
2. `dev/audit/ws3_ws9/night/codex_report_prep_33.md`, at most 45 lines:
   the descriptor as built, field by field; changed lines per file; the
   unchanged synthetic work strings; rehearsal and refusals; the exact
   command line per private step with placeholders for the operator's
   paths; what the operator's preparation script must write, as a
   checklist; anything a reference check assumes that a real input may not
   satisfy (zero fees, long-only lots, flat opening), named per driver.

## Rules

- One R process of your own at a time; other sessions' R is expected. Stop
  instead of waiting if one run of yours exceeds five minutes.
- Clocks use `as.numeric(Sys.time())`. No power-plan or affinity change.
  Nothing under `R/`, `src/`, `tests/`. Install nothing.
- No path that names a user in any file. Do not commit, push, create
  branches or change git configuration.
