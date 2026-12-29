# Codex task, campaign preparation 6: the maintainer's attention points for the pin reconciliation

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`), after preparation 5
([task](codex_task_prep_5.md)). Parity work: untimed, serial, light. Same
rules, paths and limits as preparation 5; read its "How to run" and "Rules"
sections first. They apply here unchanged.

## Why

The maintainer agreed to the row-level reconciliation and added: "No
relaxation of parity requirements." He named the places he wants looked at.
Small magnitude alone does not settle a difference. This task covers those
places on top of what preparation 5 produced
(`../parity/pin_port_reconciliation.md`, `.csv` and `_rows.csv`). Where
preparation 5 already answers a point completely, say so with the row
counts and do not repeat the work.

## The points, each answered separately

1. **`s2_sizing_batch` and `s2_sizing_combo`, with their transformed
   execution prices.** These two differ in fill price by more than the
   eight-decimal rounding of an input price (about 9e-9), and in fees. Their
   cost models transform the execution price. Rebuild every booked price of
   both workloads from the input opens and the recorded cost chain, once
   with the recorded rule (round the booked price to eight decimals) and
   once exact, and show for every fill which of the two the recorded and the
   current value equal. Then do the same for fee, cash and quantity. A fill
   that neither rule reproduces is listed with all its values.
2. **Decision-boundary discontinuities.** A price difference of 5e-9 can
   move a decision when a value sits at a threshold: a whole-unit quantity
   that rounds the other way, a selection or ranking that swaps two
   instruments, a risk or affordability limit crossed, a stale or frozen
   flag flipped. For every workload with a price-consequence difference,
   compare the discrete outcomes row by row: instrument and side of every
   fill, the set of instruments decided and held at every pulse, every
   stage, outcome and reason code of the diagnostics, and every stop. List
   every discrete difference with its pulse and the two continuous values
   that straddle the boundary. "None found" has to state how many rows were
   compared.
3. **Complete sweep vectors.** The earlier files kept only a largest
   retained pair for the sweep metrics. For every sweep workload, compare
   the complete recorded and current vectors of every candidate metric,
   retained return and retained trade, row by row, with the same bound
   discipline as preparation 5.
4. **Ranking and selection consequences.** For every sweep workload, compare
   the candidate order under each recorded ranking criterion, the selected
   candidate, and any promotion the recipe performs, between the recorded
   outcome and today's. A changed order or selection is listed with the
   criterion values of the candidates that swapped. Equal order is stated
   with the number of candidates and criteria compared.
5. **Owners for the structural and diagnostic kinds.** For every kind that
   preparation 5 left without a cited owner among the structural sweep
   records (provenance, attributes, candidate inputs) and the diagnostic
   payloads (native detail, reasons, the changed message), find the ticket
   that introduced each changed field or text. Use
   `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`, `NEWS.md`,
   `inst/design/contracts.md` and `git log -S` on the field name or the
   text. One row per field or text: what changed, the commit, the ticket or
   cut, the citation. A field with no owner is listed as undisposed.

## What to produce

1. `dev/audit/ws3_ws9/parity/pin_port_attention.md`, at most 120 lines: one
   section per point above, each starting with its counts (rows compared,
   rows reproduced, rows not reproduced or discrete differences found).
2. `dev/audit/ws3_ws9/parity/pin_port_attention_rows.csv`: every row not
   reproduced under point 1, every discrete difference under point 2, every
   sweep row outside its bound under point 3 and every changed order or
   selection under point 4, with point, workload, key, both values and what
   was tried.
3. `dev/audit/ws3_ws9/parity/pin_port_attention_owners.csv` for point 5.
4. If a result changes the class of a kind in
   `pin_port_reconciliation.csv`, do not edit that file: list the kind and
   its new class at the end of the report.
5. **The scripts.** Preparation 5 used an in-memory capture companion and
   bound calculations that were not saved. Save every script this task and
   preparation 5 need to be rerun under `dev/audit/ws3_ws9/parity/`
   (for example `pin_port_capture.R` and `pin_port_bounds.R`), each with a
   usage line, so that the reconciliation's three counts and this task's
   results can be reproduced from the repository and the recorded outcomes.
   State the commands in the report.

## Rules added to preparation 5's

- Do not conclude from size. A difference is settled only by reproducing
  both values from a stated rule, or by a citation that names the field.
- Do not judge acceptability and do not write PASS.
- If a point cannot be done with public functions and the recorded files,
  say exactly what is missing.
