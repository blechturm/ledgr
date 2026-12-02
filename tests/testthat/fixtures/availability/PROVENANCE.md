# Availability reference values

## Additional module refusals

`refusals.csv` records the installed pin's conditions for the retained target,
valuation-axis, membership-set and terminal-evidence inputs in
`dev/test_cut/pin_refusals/availability.R`. The record was captured by
`capture.R` against `C:/Users/maxth/ledgr-wt/pin-lib-7f65733f`, outside the
worktree, with output in `pin-outcomes-7f65733f-refusals/availability.rds`.
`availability.digest.csv` checks both that record and the case text. No
case returned `none`; no selected class or message is transformed.

Regenerate this table with the extractor command below, adding
`--refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals`.
The tests compare the complete recorded class chain and literal message
with `ledgr_test_expect_refusal()`; the interval adversaries use independently
stated literal acceptance/conflict outcomes instead of a pairwise implementation.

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
| `s3_stop_refuse-*.csv` | `gate/s3_stop_refuse.rds`, `run` | Twenty intended sessions; fills and stop diagnostics only. Its ledger, equity and completion are read from the owner files `finalisation/{ledger,equity,completion}.csv` with `ledgr_test_frozen_rows()` (the completion with all its columns, including `affected_exposure_basis` and `complete_performance`) |
| `s3_stale_reduction-*.csv`, `s3_risk_mark_never-*.csv` | Their corresponding `gate/<workload>.rds`, `run` | Twenty-session stale-mark weight cap and never-marked new positive exposure; the same five projected tables |
| `cleanup-condition.csv` | `gate/witness_error_cleanup.rds`, `run/error_boundary` | All seven field/value rows: observed unwind/signal order, final class vector and literal message, parent class/message/data and original-parent identity |
| `nonmember-condition.csv`, `restricted-condition.csv` | `gate/s4_nonmember_increase.rds`, `gate/s4_restricted_target.rds`, `run/condition` | Complete recorded class/message/reason/instrument IDs; the small validator cases use the recorded IDs A and B |
| `short-condition.csv` | `cut18/cut18_pin.rds`, `R1\|short_refused_after_risk` | Complete error class/message/reason/instrument IDs; the small validator cases use the recorded ID CCC |

The input definitions are in `dev/lean_core/parity/loop_workloads_slice4.R`
(state, halt, membership, stale facts), `loop_workloads_slice3.R`
(exhaustion), and `loop_workloads.R` (cleanup).
Tests reproduce these inputs with public constructors; they do not source
the parity harness or the old reference-provider implementation.

Accepted differences: **none affect any selected cell**. In
`dev/lean_core/parity/evidence/ldg3292/o1_final/accepted.csv`, each selected
gate workload has accepted changes only in `runs` and `run_telemetry`:
`EXECUTION_MODE_REMOVED`, and for runs additionally `ENV_DB_PATH`,
`IDENTITY_RULE_6`, `STORE_SCHEMA_126`. Neither table is selected. The R1
short-refusal record needs no transformation. The condition's message retains its actual
newlines, class vector, parent and callback name exactly. No call-name or
condition normalization is applied.

Run IDs, generated identities and unused feature identity are excluded by
the stated projection, rather than compared after broad normalization.
All economic rows and the complete logical diagnostic sequence are kept;
this is at most twenty sessions per case, not an imported workload corpus.

The three negative blocks already have pin-recorded literal messages:
`run/condition` for the membership/restriction validators,
`R1|short_refused_after_risk/error/fields/message` for the short validator,
and `run/error_boundary` for cleanup. The verified extractor reads these
records, including the complete class chains; no message is copied from
source. Post-risk sign/magnitude closure uses the additional module refusal
record described above.

W4 affordability and tight_cash coverage belongs to fold-carrier; no second
selection or copy remains here.

All seven odd-input runs have the shared invariant checker. Six also have
the shared lookahead checker, with facts kept and only later bars halved.
The all-cash s4_state_context run cannot satisfy the checker's equity-change
reach guard at any cutoff, so a run without exposure gets no lookahead check
(integrator, after round 1). The independent causality witnesses in the topic
file retain delayed precedence and future-fact identity checks. The failed cleanup
run is negative and has no lookahead pair.
