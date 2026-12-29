# Codex task, campaign preparation 7: can the pin build supply what its records lack?

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). Parity work: untimed, serial, light. Preparation
5's and 6's rules and run commands apply unchanged
([task 5](codex_task_prep_5.md), [task 6](codex_task_prep_6.md)); read
their "How to run" and "Rules" first.

## Why

After preparations 5 and 6
([reconciliation](../parity/pin_port_reconciliation.md),
[attention points](../parity/pin_port_attention.md)) three things cannot
be compared, because the recorded pin outcomes do not hold the inputs:

- 1,227 sweep rows of three workloads (`fe_bar_native`, `fe_declared`,
  `s5_workers_sizing`) have no derivable bound: the pin's per-instrument
  sizing, FIFO and mark traces were not recorded.
- 54 recorded paths lack the old traces, so their discrete outcomes could
  not be compared.
- 21 identity fields changed value and were not regenerated under the old
  and the new rule.

Before the maintainer is asked to accept "not comparable from the recorded
outcomes", check whether the **pin build itself** can supply what is
missing. Capturing more from the pin is not regenerating a fixture from
current code. But a rerun on the pin counts as the same run only if its
outcome tables equal the recorded ones.

## What is on this machine

All as siblings of this checkout; pass them on the command line and never
write a path that names a user into a file:

- `pin-lib-7f65733f`: the installed pin build (ledgr at `7f65733f`).
- `pin-src-7f65733f`: the pin's source tree, with the recorded runner under
  `dev/lean_core/parity/` and the two test helpers it sources.
- `pin-outcomes-7f65733f`: the recorded outcomes (`gate/<workload>.rds`),
  read-only.

## Part 1: feasibility, answered before anything is captured

Answer each with what you ran or read, in the report:

1. Does the pin's recorded runner start for the three workloads when run
   from the pin's source tree against the pin's library? If it needs an
   older package version than this machine has (DuckDB, a dependency), say
   which and stop there for that workload.
2. Does a rerun reproduce the recorded outcome? Compare every table of the
   rerun with the recorded `gate/<workload>.rds`, by a digest of each
   table's values (ordered by its key), and list every table that differs.
   A rerun that differs from the record in any outcome table is **not** the
   same run: report the difference and capture nothing from it.
3. Can the pin emit the missing traces without any change to the pin's
   code? Look for what the pin already exposes: its durable tables for a
   committed run of each candidate (ledger, fills, equity, diagnostics),
   its sweep's retained returns and trades, and any read helper. Running
   one committed run per sweep candidate through the pin's public
   `ledgr_run()` with the candidate's parameters is allowed, if its equity
   and closed trades equal that candidate's retained sweep values. Editing
   or monkey-patching the pin's functions is not.
4. Cost: minutes of R time and peak memory for the three workloads.

If the answer to 1, 2 or 3 is no for a workload, that workload stays "not
comparable", with the exact reason. Do not work around it.

## Part 2: capture and bound, only where part 1 allows

For each workload that passed part 1:

1. Capture from the pin the per-instrument inputs preparation 6 lacked
   (per candidate: fills with price, quantity and fee; marks; holdings;
   equity; closed trades; the diagnostic trace's discrete fields), keyed as
   the current build's rows are keyed.
2. Rerun preparation 6's bound derivation for that workload's rows with
   these inputs: every one of its rows gets a bound and a verdict, inside
   or outside, by the same formulas and the same four-ULP allowance. Do not
   change a formula; if one does not fit this workload's recipe, say why and
   state the right one before using it.
3. Compare the discrete outcomes of the paths that lacked traces (instrument,
   side and time of every fill; decided and held sets per pulse; stage,
   outcome, reason code and mark source of every diagnostic; stops), row by
   row. List every difference.

Then the same for as many of the 54 trace-less paths as part 1 allows,
after the three workloads.

## Part 3: the 21 changed identity values

For each of the 21 fields
([owners](../parity/pin_port_attention_owners.csv), the undisposed rows):
say whether its recorded and its current value can be **recomputed from
the recorded inputs** under the old and the new rule.

- "Old rule" means the pin's own function, called from the pin's library on
  the recorded inputs; "new rule" means the current build's function
  (library `lib-40343f75`) on the same inputs. Public or exported functions
  only on the current build; on the pin, whatever its recorded runner
  itself calls.
- Where both recompute to the recorded and current values, the field is
  attributed with evidence: cite the contract rule and the ticket that
  changed the rule.
- Where an input is missing, name the missing input. Do not infer.

## What to produce

1. `dev/audit/ws3_ws9/parity/pin_capture.md`, at most 120 lines: first the
   feasibility answers per workload; then, where captured, the counts (rows
   bounded, inside, outside; discrete rows compared, differences); then the
   21 fields; then the updated three counts for the 50 kinds, with the
   kinds that changed class named.
2. `dev/audit/ws3_ws9/parity/pin_capture_rows.csv`: every row outside its
   bound and every discrete difference (it may be empty).
3. `dev/audit/ws3_ws9/parity/pin_capture_identity.csv`: one row per
   identity field: recomputed under the old rule (yes, no, missing input),
   under the new rule, the rule's citation, the ticket.
4. The scripts, under `dev/audit/ws3_ws9/parity/`, each with a usage line.
   Prefer R: this is an R package's repository, and the earlier analysis
   scripts in Python are a reservation on the record.
5. Do not edit earlier result files. Do not copy anything into the pin's
   source tree, library or outcome folder; they are read-only.

## Rules added to those of preparations 5 and 6

- The pin's library and source tree are read-only. Work in fresh folders
  under `E:/ledgr-tmp/pin-port-all/`.
- One R process at a time. The pin and the current build are loaded in
  separate processes, never in one.
- Nothing is called equal that was not compared. Small magnitude settles
  nothing.
- Do not judge acceptability. Do not write PASS.
- Do not commit, push, create branches or change git configuration.
- Plain sentences. Lead with the feasibility answers.
