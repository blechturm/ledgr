# Cut 58 WS114 evidence

## LDG-3427 controls on the installed base

The base is `E:/ledgr-tmp/c58/base-lib`, installed from the cut's opening
commit `d22beb29` (product equal to `e2caaa78`). Rerun against any build:

```
Rscript dev/audit/cut58/ws114/controls.R <library dir | source tree> <output dir> <work dir>
```

The runner reads the focused values through the exported producers when they
exist and through `summary(bt, what = )` otherwise, so the same script reads
the base and a candidate. Stores and damaged copies go to the work dir and are
not evidence.

| File | Pins |
| --- | --- |
| `fixtures.R` | Eight fixtures through the public API (Round 3 `common.R` inputs plus the suite's refusal cases) and one damaged copy per producer boundary. |
| `controls.R` | The runner. |
| `base/controls.rds` | Everything below as R values: per fixture, `live` (the handle `ledgr_run()` returned) and `reopened`. |
| `base/values/<fixture>-<live,reopened>.txt` | `dput()` of each saved value: the four focused values, `ledgr_compute_metrics()` with attributes under the default, `metric_context = ledgr_metric_context(risk_free_rate = 0.04)` and `risk_free_rate = 0.03`, and the schedule, warm-up, execution timing, quantity step and off-session values today's summary print reads. |
| `base/prints/<fixture>-<mode>-<summary,print>-w<80,120>.txt` | Today's `summary(bt)` and `print(bt)` text. |
| `base/damage.csv` | Each public route's outcome and condition class on each damaged copy. |
| `base/reads.csv` | Connection opens, backtest reads, binds, proofs, rehashes, decoder entries, rows decoded, full validations and strategy calls, per call, cold (first call on a freshly opened handle) and warm (the same call again). |
| `base/hooks.csv` | Each counter's self-test: one probe call fires it once. |
| `callers.md` | The frozen caller list and `summary(` site classes, with the output assertions that witness a contracted disclosure. |

Fixtures: `inapplicable` (bar-native, one fill, valuation not applicable),
`refused_one` (bar-native, one primary `insufficient_cash`), `ordinary`
(declared sessions, current marks), `refused_several` (four primary refusals
on two decision times, AAA before BBB at each), `secondary_only`
(`trading_halted|insufficient_cash`, count 0), `stopped` (`INCOMPLETE`,
`valuation_horizon_exhausted`), `quickstart` (README strategy, 16 refusals)
and `evidence` (schedule, unreachable warm-up, quantity step, modeled
dividend, one off-session bar).

Damaged copies, one statement each (`fixtures.R`, `ws114_damage_cases`):

| Boundary | Fixture | Owning route refuses with | Other routes that refuse |
| --- | --- | --- | --- |
| completion diagnostics | `refused_one` | `ledgr_diagnostic_corrupt` | overview and print only |
| valuation evidence | `ordinary` | `ledgr_diagnostic_corrupt` | completion (shared decoder validation) |
| corporate-action evidence | `evidence` | `ledgr_invalid_accounting_event` | metrics (shared accounting preparer, same class) |
| sizing evidence | `inapplicable` | `ledgr_diagnostic_corrupt` | completion (the decoder reads the same summary row) |
| metric inputs | `inapplicable` | `ledgr_invalid_accounting_event` (`ledgr_compute_metrics()`) | completion (`ledgr_diagnostic_corrupt`, fill association) |

Valuation reads its marks through the shared decoder, so no store damage
reaches valuation without also reaching the completion read; on every copy at
least one focused route stays intact. The base `summary(bt)` computes metrics
before any focused producer, so the metric-input copy's overview refuses with
the metric class although completion would refuse differently; the overview
keeps that order.

## LDG-3428 oracle

`oracle_check.R` compares a candidate's controls with `base/`:

```
Rscript dev/audit/cut58/ws114/controls.R <candidate tree or library> <cand dir> <work dir>
Rscript dev/audit/cut58/ws114/oracle_check.R <cand dir> dev/audit/cut58/ws114/base <report.csv>
```

It checks, per fixture, live and reopened: every `summary(bt, what = k)` and
every overview component against the base value (allowing only the two new
completion fields and the sizing class), `identical(summary(bt, what = k),
summary(bt)[[k]])`, the metrics and withheld fields under the default and
both metric overrides; and on each damaged copy the owning refusal class, an
intact focused route's base value, the overview's refusal class and every
other route's outcome. `oracle-ldg3428.csv` is the report on the LDG-3428
commit's tree (525 checks, none failed).

The comparison runs as this dev check, not in the topic tests: its expected
values are another build's outputs, which a test can only reach through a
local base install or a frozen fixture of that build. The topic tests check
the same rules with independent expectations (literal values, the producer's
contracted equality and refusal classes).
