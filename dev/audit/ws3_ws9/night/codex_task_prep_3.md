# Codex task, campaign preparation 3: attribute the pin-port differences

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). Reading and analysis. Nothing is run against the
package except where the brief says so.

## Why

Preparation 2 ported 155 pin-outcome workloads and listed every difference
from the recorded outcomes
([report](codex_report_prep_2.md),
[kinds](../parity/pin_port_all_40343f75_kinds.csv),
[all comparisons](../parity/pin_port_all_40343f75.csv),
[runs](../parity/pin_port_all_40343f75_runs.csv)). The maintainer's rule
for this record: every difference is listed and attributed to its owning
cut, never accepted in advance. This task does the attribution. A
difference with no owner is the important output, not a failure of the
task.

## What to produce

1. `dev/audit/ws3_ws9/parity/pin_port_attribution.csv`: one row per row of
   the kinds file (118 kinds), with these columns:
   - `table`, `column`, `status`: copied from the kinds file;
   - `workloads`: the number of workloads the kind appears in;
   - `owner`: the cut, workstream or ticket that changed this behaviour, or
     `UNEXPLAINED`;
   - `rule`: one sentence saying what changed, in plain words;
   - `evidence`: where that change is recorded, as a repository path with a
     line or heading (the contract, `NEWS.md`, `tickets.yml`, an RFC, the
     parity `README.md` in this folder), or a commit;
   - `checked`: how you confirmed that this kind is that change and not
     something else hiding behind it: `value` when you verified it on the
     values (for example, every differing price is equal once rounded to 8
     decimals), `structure` when the kind is a column or table that was
     renamed, added or removed, `reading` when you only read the rule.
2. `dev/audit/ws3_ws9/parity/pin_port_attribution.md`: at most 120 lines.
   - First: the number of kinds per owner, and the number unexplained.
   - Then every `UNEXPLAINED` kind and every kind confirmed by `reading`
     only, each with the workloads it touches, the largest absolute
     difference, one example pair of values, and what would settle it.
   - Then the recipes that did not reproduce the recorded behaviour for a
     reason of the port itself (the report names the two restart recipes
     whose repaired second attempt refuses with `ledgr_run_hash_mismatch`,
     and the 26 with reader refusals): say for each group whether the
     recorded outcome was a success or a refusal, and whether today's
     refusal is the same condition.

## Rules for the attribution

- Start from the sources that already name expected differences: section
  "Differences to expect" of [the pin map](../parity/pin_port_map.md),
  [README.md](../parity/README.md) in this folder, `NEWS.md` under
  "ledgr 0.3.0", and `inst/design/contracts.md`.
- One kind can hide two causes. A cash or equity difference downstream of
  exact prices is attributed to exact prices only if the size fits: check
  that the differences in a workload vanish, or shrink to rounding, when
  the recorded prices are compared at 8 decimals. Where a kind's largest
  difference is far above rounding (the kinds file shows differences of 2,
  5, 10.5, 51 and 105 in some rows), look at the rows in the comparisons
  file and name the cause for those rows separately.
- Do not attribute by resemblance. If you cannot point at the rule and at
  values that fit it, write `UNEXPLAINED`.
- Columns present only in the recorded outcome or only on this build are
  attributed to the change that renamed, added or removed them, with the
  place that says so.
- Do not judge whether a difference is acceptable. Do not write PASS.

## Limits

- Read-only on everything except the two files named above. Do not change
  the runner, the CSVs of preparation 2, the report, or anything under `R/`,
  `src/`, `tests/`, `man/`, `inst/`, `vignettes/` or `dev/lean_core/`.
- You may load the comparison CSVs in R to count and check values: one
  command per call, serial, no pipes, no environment prefixes. Do not rerun
  workloads.
- No path that names a user in any file you write. Search for `Users/`
  before you finish.
- Do not commit, push, create branches or change git configuration.
- Plain sentences. Lead with the counts.
