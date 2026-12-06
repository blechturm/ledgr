# Risk reference values

Frozen outcomes of the old engine at `7f65733f`, never regenerated from the
guarded implementation. Regenerate with the verified extractor, which loads
no ledgr and checks all file/record digests before writing any output:

```sh
Rscript --vanilla dev/pin_reference/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --refusals=<pin-outcomes-7f65733f-refusals> --topic=risk --out=<temporary-output-directory>
```

Selection: `dev/pin_reference/pin-reference/risk.R`. Source digests are committed in
`dev/lean_core/parity/evidence/ldg3282/oracle_records.csv` and
`oracle_tables.csv`.

| File | Source | Selection |
| --- | --- | --- |
| risk-cases.csv | cut18/cut18_pin.rds (`4a24acc9...c802`) | Thirteen named R1 cases from cut18_witness.R: caps (including the floating-point adversary), negative reducing exposure, zero/negative/missing equity, long-only, order with a bad mark, missing/zero price and short refusal. Complete value, or first condition class and literal message. |
| risk-decisions.csv | gate/s2_sizing_combo.rds (`2f409dc4...4d2c`), run/run_diagnostics | All decision rows, projected to diagnostic sequence, timestamp, instrument, stage, pre/post-risk target and prior position. |
| retaining-entry.csv | gate/s4_life_capacity_p1.rds, sweep/prefix_reads | First strategy read: timestamp and opening-event population only. |
| retaining-refusal.csv | gate/s4_wrap_plan_p1.rds, sweep/sweep | Recorded capacity refusal class and literal message. |
| retaining-at-room.csv | gate/s4_wrap_plan_p1_eq.rds, sweep/sweep | The same workload at its room: the recorded outcome is the strategy's own error after the appends, not the capacity refusal. |
| refusals.csv | `pin-outcomes-7f65733f-refusals/risk.rds`, recorded by `dev/test_cut/pin_refusals/capture.R` from the cases in `dev/test_cut/pin_refusals/risk.R` (digests in `risk.digest.csv` there) | Three refusals with no literal in contracts.md: a strategy return missing an instrument, a non-finite post-risk quantity, a cap above one resolved through `ledgr_param()`. Class chain and message, as `ledgr_test_condition()` makes them. |

Inputs are reproduced in `risk_record_cases()` and the existing self-contained
`costed_run` reference. Numeric module values are lossless base-R text
(`deparse`, `digits17`, `keepInteger`, `keepNA`, `showAttributes`), read back
as exact typed objects and compared with `identical()`. Gate tables retain
A0 canonical text (doubles `%.17g`, ISO UTC timestamps). No tolerance.

Accepted differences: `ldg3292/o4_final/accepted_cut18.csv` authorizes only
RISK_MERGE_CALL for selected R1 equity/price refusals: the condition call
owner becomes ledgr_apply_risk_plan. Calls are outside this projection;
class and message are copied unchanged. No transformation of a selected
cell is applied. Other selected R1 values are IDENTICAL in the recorded
oracle check in both modes. `o1_final/accepted.csv` changes only runs and
run_telemetry for s2_sizing_combo; selected diagnostics are unchanged.

The capacity witness isolates the retaining-handler boundary of the recorded
wrapped plan workload: one opening, three pulses on one instrument (room
three beyond entry), four incoming rows. Its opaque closures expose only
events(), not private state. It asserts the recorded refusal and unchanged
entry prefix, rather than private fields or hand-derived boundary values.
These two gate projections have no accepted difference. It is a negative
module witness, so there is no reference run or lookahead cutoff.

The recorded refusals equal the current product's class chain and message.
The unresolved `ledgr_param()` setup refusal (contracts.md: refuse at setup
with `ledgr_invalid_risk_plan`) is newer than the pin: the pin compiles such a
value and fails later (as `ledgr_invalid_post_risk_targets` on a run, or
`ledgr_invalid_risk_model` when a later step's weight is invalid), so it has
no record here; tests/testthat/test-target-risk-transformation.R asserts the contracted class and keeps the
literal the rule was written with.
