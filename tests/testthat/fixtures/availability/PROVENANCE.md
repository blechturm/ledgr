# Availability reference values

Frozen outcomes of the old engine pin `7f65733f`. No expected cell is
computed with the current package. Regenerate only from the recorded pin:

```sh
Rscript --vanilla tools/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --topic=availability
```

The selection is `tools/pin-reference/availability.R`. The extractor loads
no ledgr. Its verified readers check each source file against
`dev/lean_core/parity/evidence/ldg3282/oracle_records.csv` and each selected
table or module record against `oracle_tables.csv` there, before any output
is written. Those manifests contain the complete SHA256 values.

Every cell is text. Doubles use `%.17g`, times use ISO 8601 UTC, and missing
values use `NA`. There is no tolerance, rounding, or current-code baseline.

| Outputs | Source | Selection |
| --- | --- | --- |
| `s4_state_context-*.csv` | `gate/s4_state_context.rds`, `run` | Ten-session membership/state case; all logical diagnostics, fills, ledger, equity and completion, projected to the columns listed in the extractor |
| `s4_halt-*.csv` | `gate/s4_halt.rds`, `run` | Ten-session opening-time halt case, the same five projected tables |
| `s4_membership-*.csv` | `gate/s4_membership.rds`, `run` | Ten-session changing-membership case, the same five projected tables |
| `s4_stale_facts-*.csv` | `gate/s4_stale_facts.rds`, `run` | Ten-session stale close and trading-status case, the same five projected tables |
| `s3_stop_refuse-*.csv` | `gate/s3_stop_refuse.rds`, `run` | Twenty intended sessions; only the recorded accepted prefix and its stop diagnostics/completion, the same five projected tables |
| `s3_stale_reduction-*.csv`, `s3_risk_mark_never-*.csv` | Their corresponding `gate/<workload>.rds`, `run` | Twenty-session stale-mark weight cap and never-marked new positive exposure; the same five projected tables |
| `tight_cash-*.csv` | `gate/tight_cash.rds`, `run` | Ten bar-native pulses, 100 cash, four target updates; projected fills, ledger, equity and complete logical diagnostics; no completion table |
| `cleanup-condition.csv` | `gate/witness_error_cleanup.rds`, `run/error_boundary` | All seven field/value rows: observed unwind/signal order, final class vector and literal message, parent class/message/data and original-parent identity |
| `nonmember-condition.csv`, `restricted-condition.csv` | `gate/s4_nonmember_increase.rds`, `gate/s4_restricted_target.rds`, `run/condition` | Complete recorded class/message/reason/instrument IDs; the small validator cases use the recorded IDs A and B |
| `short-condition.csv` | `cut18/cut18_pin.rds`, `R1\|short_refused_after_risk` | Complete error class/message/reason/instrument IDs; the small validator cases use the recorded ID CCC |
| `affordability.csv` | `cut18/cut18_pin.rds`, `W4` | Seven cases: mixed_generators, insufficient_cash, blocked_generator, all_generators, no_generators, tolerance_edge, one_candidate; every accepted/insufficient boolean and exact final cash; inputs copied from `cut18_witness.R` |

The input definitions are in `dev/lean_core/parity/loop_workloads_slice4.R`
(state, halt, membership, stale facts), `loop_workloads_slice3.R`
(exhaustion), `loop_workloads.R` (cleanup), and `cut18_witness.R` (W4).
Tests reproduce these inputs with public constructors; they do not source
the parity harness or the old reference-provider implementation.

Accepted differences: **none affect any selected cell**. In
`dev/lean_core/parity/evidence/ldg3292/o1_final/accepted.csv`, each selected
gate workload has accepted changes only in `runs` and `run_telemetry`:
`EXECUTION_MODE_REMOVED`, and for runs additionally `ENV_DB_PATH`,
`IDENTITY_RULE_6`, `STORE_SCHEMA_126`. Neither table is selected. The W4
cases have no entries in `o4_final/accepted_cut18.csv`; their value records
need no transformation. The condition's message retains its actual
newlines, class vector, parent and callback name exactly. No call-name or
condition normalization is applied.

Run IDs, generated identities and unused feature identity are excluded by
the stated projection, rather than compared after broad normalization.
All economic rows and the complete logical diagnostic sequence are kept;
this is at most twenty sessions per case, not an imported workload corpus.
