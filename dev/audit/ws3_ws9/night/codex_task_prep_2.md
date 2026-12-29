# Codex task, campaign preparation 2: port 164 pin-outcome workloads

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). Parity preparation: untimed, serial, light.

## Decision this implements

The maintainer decided (2026-12-29, recorded on `plan/release-v0.3.0`):

- Port steps 1 to 6 of [the pin map](../parity/pin_port_map.md): 164
  workloads through exported functions and copied fixtures, on top of the
  five crossover workloads already ported in
  [pin_port.R](../parity/pin_port.R).
- Record the 64 engine-internal workloads (steps 7 to 11: the `max_pulses`
  field, explicit fold lists, other single internals, fold seats, the fold
  probe) and the 2 retired ones as **not ported**, with the reason per
  class. Do not rebuild the probe.
- Differences are listed and attributed to their owning cut, never accepted
  in advance. Tables with no public reader are listed as not compared.

Read the pin map and `../parity/README.md` (section 6) first. The map was
made by reading only; its counts are not observations. Where the code
disagrees with the map, the code decides and your report says so.

## What to produce

All new files under `dev/audit/ws3_ws9/parity/`. Leave `pin_port.R`,
`compare.R`, `dense_port.R` and every committed CSV as they are; source
`compare.R`, do not copy it.

1. `pin_port_all.R`: the runner for the 164 workloads, same usage shape as
   `pin_port.R`:
   `Rscript --vanilla dev/audit/ws3_ws9/parity/pin_port_all.R <ledgr library> <repository root> <pin outcomes dir> <out dir> [workload,...]`.
   - The recipes come from the recorded runner under `dev/lean_core/parity/`
     and its workload files. Reproduce each recipe as recorded. Do not
     simplify a workload, change its inputs or drop a path to make it run.
   - Public functions only: nothing reached through `:::` or
     `asNamespace()`. A workload that cannot be expressed that way is not
     one of the 164; list it as not ported with its reason.
   - Strategy admission: v0.3.0 refuses a strategy that captures data or
     reads an option. Move the captured value into `params`, as
     `dense_port.R` does, and keep a flag that runs the strategy as
     recorded so the refusal itself can be shown. Record per workload which
     repair it needed.
   - The four copied-fixture workloads: copy the fixture construction from
     history into one file, `pin_port_fixtures.R`, citing the `git show`
     address each part came from. Pure data construction only.
   - One workload's failure must not stop the others: record the stage and
     the condition class and go on.
2. `pin_port_classes.csv`: one row per recorded workload (all 235):
   workload, class (as in the map's table), step, ported (`yes`, `no`),
   reason when not ported, strategy repair (`none`, `params`, `other`).
   The 64 internal and 2 retired workloads appear here as not ported.
3. Output CSVs written by the runner into `<out dir>`, named as the
   crossover port names its files with `pin_port_all_` as prefix: runs,
   differences, kinds, stages, and a `not_compared` list of the recorded
   tables that have no public reader, per workload class.
4. `codex_report_prep_2.md` in this `night/` folder: what was ported, the
   observed counts (workloads run, workloads with no difference, workloads
   with differences by kind, workloads that stopped and at which stage),
   every place the map was wrong, and what you could not do. Do **not**
   attribute differences to cuts yourself; list them by kind. Attribution
   is the reviewer's.

## How to run

One command per call, no pipes, no environment prefixes, no `cd`:

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla dev/audit/ws3_ws9/parity/pin_port_all.R <ledgr library> . <pin outcomes dir> <out dir> [workload,...]
```

- `<ledgr library>`: `lib-40343f75` inside the folder `ws3-ws9-env`, a
  sibling of this checkout (integration `b5f06b03` plus Cut 69).
- `<pin outcomes dir>`: the folder `pin-outcomes-7f65733f`, a sibling of
  this checkout. Read-only: never write into it.
- `<out dir>`: a fresh folder under `E:/ledgr-tmp/pin-port-all/`. When the
  whole run is complete, copy the result CSVs into
  `dev/audit/ws3_ws9/parity/` with the build in their names, as the
  crossover CSVs are named.
- **Never write those sibling paths, or any path that names a user, into a
  committed file.** They are command-line arguments only. Before you
  finish, search every file you wrote for the user name in the path of this
  checkout and for `Users/`; there must be no hit.

## Rules

- Serial only: one R process at a time, no workers beyond what a recorded
  recipe itself asks for. Other qualification jobs share this machine.
  Disposable stores in the R temporary directory; set `TMPDIR`, `TMP` and
  `TEMP` inside the script to a folder under `E:/ledgr-tmp/pin-port-all/`.
- Work up in the map's order (step 1 first) and run each step's workloads
  as you port them. If the whole set would take more than about forty
  minutes of R time, stop after the steps that fit, and say in the report
  which steps ran.
- Change nothing under `R/`, `src/`, `tests/`, `man/`, `inst/`, `vignettes/`
  or `dev/lean_core/`. Do not install or update packages. Do not use
  `pkgload::load_all()`; the installed library is the build under test.
- No timing claims: nothing here is a measurement.
- Do not commit, push, create branches or change git configuration. Do not
  touch the power plan or process affinity.
- Plain sentences in the report. No verdict words such as PASS for the
  parity itself: the port lists differences, and listing is the result.
