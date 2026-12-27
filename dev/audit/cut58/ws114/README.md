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

## Review round 1

The [close review](../../../../inst/design/ledgr_v0_2_3_spec_packet/ws114_close_review.md)
returned CHANGES_REQUIRED (F1-F7). Fixes:

- F1: the summary lead is built as at most eight lines of at most 80
  characters with no blank line. An applicable assumption warning takes one
  lead line (`WARNING: assumption-backed: ...`) before the return; its detail
  lines, which name each declaring argument, follow the lead under
  `Assumption details:`, ahead of the metric sections. The point hint follows
  the lead. A withheld or window line that would pass 80 characters drops its
  parenthetical; the sections keep the detail.
- F2: the stop reason appears once per print, in the status line. The
  STOPPED valuation headline keeps the stop pulse and holdings, and the
  summary's Completion Evidence omits its `Stop Reason` line. The focused
  valuation print keeps the reason in its headline. The focused completion
  print keeps the reason on its `Stop Reason:` line.
- F3: `summary(bt, what = )` reads a named or attributed selector as its bare
  string.
- F4 (as first fixed; superseded below by the maintainer's disposition):
  the overview value gained `status`, the run's persisted status. Without
  completion evidence both prints show `<status> (completion evidence
  unavailable)` and one unavailable cash count with no hint.
- F5: `contracts.md#contract-verification-store-and-codebase-gates` indexes
  `ledgr_invalid_summary_what`.
- F6: the vignette Markdown with backtest prints, and README, were
  re-rendered (`tools/render-vignettes-gfm.R`, `README.Rmd`), replacing the
  earlier hand edits.
- F7: the pending markers on the completion-and-valuation and
  corporate-action sections are removed (their inspection obligations are
  delivered); `decisions.md` drops those two rule groups from the
  inspection row. Other sections keep their markers.

`fault_check.R` plants one fault per strengthened witness in a scratch copy;
`fault-check-r1.csv` shows every planted fault turns its topic test red.
`oracle-r1.csv` repeats the oracle on the round 1 tree, with the `status`
field checked against the base completion status.

## Re-review 1 and the F4 disposition

[Re-review 1](../../../../inst/design/ledgr_v0_2_3_spec_packet/ws114_close_rereview_1.md)
closed F1, F2, F3, F5 and F7 and raised F8-F10; F4 went to the maintainer.

- F8: a run ID wider than the lead line is clipped there with `...` and
  printed in full as `Run ID:` after the lead. Witness: the frozen-run case of
  the first-screen test uses a 64-character ID.
- F9: the assumption details are built once per print and feed both the lead
  warning line and the detail block.
- F10: the F2 note above names which focused print keeps the reason.
- F4, maintainer disposition "Inside completion" (2026-12-27): the overview's
  top-level `status` and its extra `SELECT` are removed; the components are
  the ticket's list again. Without completion evidence the completion value's
  `completion_status` is the run's persisted status, carried on the read
  connection from the run row `ledgr_backtest_read_connection()` already
  loads (`ledgr_run_source_row()`), and its evidence fields stay typed
  missing. Both prints read the status from the completion component.
  `statements-base.csv` and `statements-candidate.csv` (`statement_trace.R`)
  count `dbGetQuery`, `dbSendQuery`, `dbExecute` and `dbSendStatement` for
  `print(bt)` and the summary on four runs, cold and warm, including a DONE
  run without its completion row: the counts are identical on the base and
  the candidate.
- `fault-check-rr1.csv` repeats the planted faults on this tree, with the F8
  fault and the F4 fault now reverting the completion status to unknown.
  `oracle-rr1.csv` is the strict checker restored to the ticket's component
  list.
- F6 is not applied: the reviewer's reverse patch does not apply to this
  worktree (`git apply --check` reports 11 vignette files that do not
  apply). The working
  files carry CRLF line endings and the patch LF.

## LDG-3429 retirement

`oracle-ldg3429.csv` repeats the oracle on the retirement commit's tree (525
checks, none failed). `candidate/` holds that tree's controls, in the same
layout as `base/`: the new `summary(bt)` and `print(bt)` text at 80 and 120
columns, the damaged-copy outcomes and the read counts. The overview's read
counts equal the base `summary(bt)` on every fixture; reprinting a saved value
records no open, read, bind, proof, rehash or decode.

Dispositions of the frozen list in `callers.md`:

- `R/`: the three functions became the internal producers
  `ledgr_backtest_completion()`, `ledgr_backtest_valuation(bt, con)` and
  `ledgr_backtest_corporate_actions(bt, con)`; `print(bt)` and the overview
  call them. The value classes, their print registrations and help topics stay;
  the topics now describe the values `summary(bt, what = )` returns.
  `_pkgdown.yml` keeps those three topic entries as value topics.
- Tests: all 70 lines converted to `summary(x, what = )`. The supplied-
  connection assertion stays on `ledgr:::ledgr_backtest_corporate_actions(bt,
  con)` and the same refusal is asserted through `summary(bt, what =
  "actions")`. The `summary(` output assertions marked as contracted keep an
  explicit `print()` (LDG-3428 commit); the two others assert values. The
  public-name topic (`test-export-and-family-name-shapes.R`) asserts the three
  names are not exported, as the orchestrator directed.
- Vignettes: the 15 `.qmd` lines and the two passages that promised an
  invisible handle are corrected. The committed `.md` renderings were edited on
  the same lines (code, prose and the printed `Full policy record` pointer)
  rather than re-rendered; their other printed output predates the new first
  screen.
- `dev/`: the shared timing workload now checks completion through
  `ledgr_run_info()`, which both builds export; `round3/capture.R` records the
  public call of the build it captures. The round 1 gallery runner, the json
  probe, the Round 3 overview and Task 4 probes and the two RFC spike scripts
  are labelled historical. Closed-cut evidence runners are left as they are.
