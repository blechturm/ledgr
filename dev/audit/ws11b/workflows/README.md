# WS11b · Investigation B · The six research workflows

Role: Type 2 audit evidence for the maintainer's WS11b brief, Section 6, with the
four [WS11a research questions](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-research-questions)
and the [revision 65](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65) lens.
Status: provisional, 2026-12-28. Agent-drafted (Claude, workflows agent) from an
orchestrator brief that is itself agent-drafted from the maintainer's brief. Not reviewed.
Nothing here is a decision, ticket or accepted obligation.
Observed on: `audit/ws11b-v0.3.0` at `4bbd890d` (product identical to Cut 58 `e062efe0`),
installed ledgr 0.3.0 from the audit library; R 4.6.1, dplyr 1.2.1, TTR 0.24.4,
DuckDB 2.0.1 ([environment](../environment.md)). Synthetic and packaged demo data only.

**Short answer.** All six tasks complete on the Cut 58 baseline through documented
public operations and ordinary R joins on documented keys, live and reopened, and on a
copied store whose original was moved away. Cut 58 removed most of the Round 3 friction:
the cash-refusal point hint (also available as values), the compact explanation with
`execution_ts_utc`, `run_id` on every result table, the time join in the
reconciliation help, `wf$candidate_comparison`, `ledgr_walk_forward_list()` and
`ledgr_run_preparation()` all worked as documented. No correctness or data-loss defect
was found, and no ordinary recommended workflow gave a silently misleading result, so
there is **no escalation**. What remains is one ordinary-R obstacle (W1: printing a
history frame after `select()` or `mutate()` errors), several steps that need
knowledge found only in contracts or nested records (W2, W3, W6), and two live/reopened
asymmetries that other agents own (W4, W7).

## Six-workflow findings

"Internals" uses the revision 65 list; the full check is [below](#revision-65-assessment).
M1 status: `baseline` = current behaviour; `pending-M1`; `new` = WS11b finding;
`revalidate-after-M1`.

| Task | Shortest correct public example ([WS12 handoff](#ws12-handoff-verified-shortest-examples)) | Prerequisites a researcher needs | Next-question operations | Manual reconstruction | Information lost | Live vs reopened | Usable in ordinary R | Fact vs inference | Limitations | Classification | M1 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 Explain an indicator strategy's first trade | First fill, then `ledgr_run_explain(bt, id)` and the help's reverse lookup on `execution_ts_utc`, then `ledgr_pulse_snapshot(exp, ts_utc, params = info$params, feature_params = info$config$feature_params)` | Decision time versus attempt time; next-open timing; the pulse needs the experiment object | `ledgr_pulse_features()`, `ledgr_pulse_wide()`, `ledgr_history_frame()`, `ledgr_run_info()`, `ledgr_run_preparation()` | The run's parameters must be passed again to the pulse (W2); a crossing needs a second pulse at the prior decision | Indicator values the strategy consulted are not recorded; the decision's `feature_identity` is the configured record (`feature_identity_source = "configured"` on this run) | Decision rows identical; the pulse needs `exp` (author) or hand-rebuilt definitions (colleague, task 6) | Yes for fills and explanations; a history frame needs `as_tibble()` before `select()`/joins (W1) | Fill, target, outcome: recorded. Indicator values: recomputed from sealed data by the same preparation, not recorded consumption | W1, W2 | No demonstrated problem in the core route; W1 teaching; W2 convenience | baseline |
| 2 Validate a custom indicator independently | `ledgr_pulse_snapshot(exp, last session)` then one `ledgr_history_frame(..., lookback = Inf, min_observations = 0, layout = "long")` per series, `as_tibble()`, join on `ts_utc` (+ `instrument_id`), compare | The default `min_observations` drops a warm-up instrument; `input_carried` and carry policy; one feature per call | `ledgr_indicator_dev()`, `ledgr_history_info()`, `ledgr_run_preparation()` (`kind`, `provider_version`, `provider_attested`) | One read per series and a join (ordinary) | None in values: warm-up `NA`, the gap and carried inputs are explicit (`missing_reason`, `input_carried`) | Values need an experiment; preparation reads on a reopened run | After `as_tibble()`; otherwise W1 | Values recomputed; preparation describes definitions, not use | W1 | No demonstrated problem; W1 teaching | baseline |
| 3 Explain how a rebalance produced positions | `bind_rows()` of `ledgr_run_explain(bt, id, t)` per instrument + diagnostics `stage == "sizing"` at `decision_ts_utc == t` + reconciliation at `ts_utc == t` + fills at the attempt time | Stage-specific column meanings in diagnostics (W3); decision vs attempt time; reconciliation time join | `summary(bt, what = "sizing")`, `ledgr_results(bt, "diagnostics" / "reconciliation" / "fills" / "equity")` | Four tables joined on instrument and decision time; weights inferred as `target * price / (invest_fraction * equity)` needs the fraction from the strategy source | Weights and invest fraction are not recorded unless the author returns `intent_reason`; requested, pre-floor and rounded quantities are recorded | Identical | Yes, on documented keys | Requested, pre-floor, rounded quantities, marks, fills, cash: recorded. Weight: inferred | W3; agent C2 owns multi-instrument detail | Teaching (W3) | baseline |
| 4 Explain a trade that did not execute | `print(bt)` hint, or as values `summary(bt, what = "completion")$first_insufficient_cash_*`, then `ledgr_run_explain(bt, id, t)`; price from the execution diagnostic, cash from reconciliation at `t`; the other leg via the other instrument's explanation at the same attempt time | "Other leg" of a rotation (Round 3 F15); refusal vs `no_action` | `ledgr_run_compare()`, `summary(bt, what = "completion")`, diagnostics, reconciliation | Joining the other instrument's row to see why cash was short (ordinary) | Motive for the target is not recorded | Identical on a reopened store | Yes | Outcome and reason recorded; "short because the sale failed" is the reader's inference across two rows | Teach F15 | No demonstrated problem | baseline |
| 5 Compare candidates and evaluate out of sample | In sample: `ledgr_sweep_review(sw, rank_by = desc(sharpe_ratio))`, `ledgr_candidate(review$ranked, 1)`, `ledgr_promote()`. Out of sample: `wf$candidate_comparison |> filter(selected)`, settings by `ledgr_walk_forward_grid()` join on `session_id`, `params_hash`, `feature_params_hash`; held-out run by `ledgr_run_open(snapshot, test_run_id)` | Q6 call shape not yet available (W5); labels are names, settings come from the grid; promotion is in sample; carry chains test windows | `ledgr_walk_forward_list()`, `ledgr_walk_forward_open()`, `ledgr_promotion_context()` | Grid join for settings (documented keys) | Unselected candidates have no held-out evaluation (`no_test`), stated as such | `candidate_comparison` identical; `test_runs` holds handles live and ID strings reopened (W4) | Yes | Scores and links recorded; "the selection generalises" is not evidence | W4 (C1), W5 (M1), W8 (C2), W9 | pending-M1 for Q6; otherwise teaching | pending-M1 (Q6), revalidate-after-M1 (Q3 scores) |
| 6 Reopen a colleague's experiment and explain the same decision | `ledgr_snapshot_list(path)`, `ledgr_snapshot_open(path, id, verify = TRUE)`, the three list readers, `ledgr_run_open()`, `ledgr_run_explain()`, `ledgr_promotion_context()`, `ledgr_run_info()`, `ledgr_run_preparation()`, `ledgr_run_strategy(trust = FALSE)` | Promotion's source sweep ID may differ from the saved sweep ID (W6); inspecting source never executes it | As task 1, plus `ledgr_sweep_open()`, `ledgr_walk_forward_open()` | Indicator definitions rebuilt by hand from preparation `params` to recompute values without running recovered code (W2); promotion-to-saved-sweep link by candidate ID and hashes (W6) | Consulted values; the in-session sweep ID when saved under another name (W6) | Copy read in a fresh process with the original moved away: decision, promotion, sweep, walk-forward and held-out run all reopened; the WS11 facilitator's attach-to-old-path failure did not reproduce | Yes | Recorded facts vs a colleague's recomputation vs stored source text are separable | W2, W6, W7 | Teaching + v0.3.1 convenience | revalidate-after-M1 (Q5 format transition) |

## Material findings

| # | Task | Observed | Consequence | Evidence | Proposed remedy · owner | Classification | M1 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| W1 | 1, 2 | dplyr verbs keep class `ledgr_history`. `print()` then refuses with `ledgr_invalid_history_result` ("`x` must be an intact ledgr history frame or matrix") after `select()` or `mutate()` in either layout, so any chain containing them fails at autoprint; after `filter()`, `head()`, `bind_rows()` or `[` it prints a header (sessions, included instruments, source) that no longer describes the rows. `ledgr_history_info()`, `ledgr_passed_warmup()` and `ledgr_history_matrix()` refuse every structurally changed frame, and adapt correctly where they accept one, so no helper answers from stale metadata. Long `rename(value = ...)` then `ledgr_history_matrix()` gives a raw `simpleError` ("replacement has length zero"). `as_tibble()` worked in all 20 layout × verb cases. The help never mentions it. | The natural aligned-series recipe (task 2, WS11a A) errors at autoprint with no hint; a researcher must know the frame is a validated record. | [history_verbs.csv](evidence/history_verbs.csv), [history_verbs.txt](evidence/history_verbs.txt), [task1.txt](evidence/task1.txt) lines 99-106, [task2.txt](evidence/task2.txt) lines 92-138 | Smallest: teach `as_tibble()` before reshaping (WS12, plus one help sentence). Candidate repair, presentation only: when the frame is no longer intact, print it as a plain data frame with one line naming `as_tibble()`, and give the rename case a classed refusal. Maintainer to decide whether this obstructs task 2 enough for v0.3.0; otherwise v0.3.1. | Discoverability/teaching → WS12; print fallback v0.3.1 unless judged an obstruction | new |
| W2 | 1, 6 | Explanations carry no indicator values. Recomputing them needs the experiment and the run's parameters retyped into `ledgr_pulse_snapshot()` (missing ones refuse; different ones are accepted and describe another configuration). A colleague without the author's objects rebuilds native definitions from `ledgr_run_preparation()$params` by hand; a custom closure cannot be rebuilt without running recovered code. | Manual identity transfer between objects that ledgr already links. Not silent for the author who reuses `ledgr_run_info()` fields. | [task1.txt](evidence/task1.txt) lines 61-91, [task6_read.txt](evidence/task6_read.txt) lines 101-119 | Teach the run-info recipe and the limits of recomputation (WS12). A pulse built from a run (`ledgr_run_open()` handle plus decision time) is a convenience for the existing v0.3.1 research-read follow-ups, not v0.3.0. | Useful convenience → v0.3.1; teaching → WS12 | new |
| W3 | 3 | Sizing rows (`stage == "sizing"`) hold requested (`target_before_risk`), post-guard pre-floor (`target`) and rounded (`quantity`) quantities with the sizing mark (`price`). In decision rows `quantity` is the holding, in execution rows the traded amount. These meanings are in [contracts.md](../../../../inst/design/contracts.md) ("Durable `run_diagnostics` rows use stage `sizing`"), not in `?ledgr_results`, which lists "decision, risk, execution, reconciliation and stop" stages only. `detail` is `NULL` on every row here. | Explaining rounding needs a design document; a reader can misread `quantity`. | [task3.txt](evidence/task3.txt) lines 70-111 | Document the stage column meanings in `?ledgr_results` (help text) and teach the four-table rebalance join (WS12). Agent C2 owns the multi-instrument question. | Discoverability/teaching → WS12 | new |
| W4 | 5 | Live `wf$test_runs` holds `ledgr_backtest` handles; reopened it holds ID strings (documented in `?ledgr_walk_forward_open`). The vignette cleanup `invisible(lapply(wf$test_runs, close))` errors on a reopened session. | Same field, two types; resource cleanup needs to know which object you hold. | [task5.txt](evidence/task5.txt) lines 258-262 | Refer to agent C1 (C1/C2 resource ownership); no recommendation here. | Refer to C1 | baseline |
| W5 | 5 | Q6 shape `ledgr_candidate(review, 1)` fails with an unclassed tibble error ("Tibble columns must have compatible sizes"); `ledgr_candidate(review$top, 1)` refuses (classed, missing `params`, `provenance`); `ledgr_candidate(review$ranked, 1)` works today and records "member 1 of 12" in the promotion. | Today's route needs knowing `review$ranked`; the natural call gives a raw error. | [task5.txt](evidence/task5.txt) lines 78-122 | Covered by the accepted M1 Q6 decision; M1 should confirm the review method replaces today's raw error. | Existing accepted obligation → M1 | pending-M1 |
| W6 | 6 | `ledgr_sweep_save(sw, snapshot, sweep_id = "name")` then promoting from the live sweep records the in-session ID (`pc$source_sweep$sweep_id`); the saved artifact carries only "name"; `ledgr_sweep_open(snapshot, <recorded id>)` refuses with `ledgr_sweep_not_found`. The vignette promotes from the reopened saved sweep and avoids this. | A colleague cannot follow the promotion to its saved sweep and must match candidates by ID and hashes. Loud, not silent. | [task6_read.txt](evidence/task6_read.txt) lines 159-191 | Refer to agent C1 (C4 promotion provenance). Teach "promote from the saved sweep, or keep the default ID" (WS12); recording the origin ID on save is a v0.3.1 candidate. | Teaching; convenience → v0.3.1 | revalidate-after-M1 |
| W7 | 6 | `ledgr_run_promotion_context(exp, run_id)` returned the same value as `ledgr_promotion_context(bt)` when `exp` was a stub experiment with a dummy strategy on the same store; the experiment acts only as a store locator. | A colleague must construct an experiment to use this reader. | [task6_read.txt](evidence/task6_read.txt) line 120 | Refer to agent C1 (H1 promotion readers). | Refer to C1 | new |
| W8 | 5 | At 80 columns the sweep and review prints show the first three parameters in declaration order, so a constant `qty = 5` takes a column while varying `slow_n` is hidden; rows 1 and 7 of the sweep look identical with different Sharpe ratios. | Display can suggest duplicate settings; values are intact. | [task5.txt](evidence/task5.txt) lines 5-75 | Refer to agent C2 (sweep analysis). | Refer to C2 (presentation) | new |
| W9 | 5 | Without walk-forward, a held-out check promotes the candidate on an extended snapshot (`require_same_snapshot = FALSE`, refused by default with a clear classed message). Its later rows start from the in-sample path's state. | An author-computed "held-out return" is not a fresh evaluation. | [task5.txt](evidence/task5.txt) lines 154-159 | Teach walk-forward as the supported held-out route (WS12). | Teaching | baseline |

Observations that need no action: fills, trades, equity, returns and availability now lead
with `run_id` (Round 3 F19); the reconciliation help's time join works and the
`diagnostic_seq` join returns 0 execution rows as the help now says (Round 3 F11);
the point hint is executable text and its fields are values (no console parsing);
`print(summary(bt))` leads with at most eight lines; the promotion print is 11 lines.

## WS11a research questions on the Cut 58 baseline

| Question | Result | Disposition |
| --- | --- | --- |
| A · Aligned indicator histories | Two TTR outputs and closes align on `ts_utc`; both bands equal `TTR::BBands` to 1e-10 over 65 closes with 19 warm-up `NA`s ([task2.txt](evidence/task2.txt)). `feature = c(a, b)` refuses (one name per call). The default `min_observations` returns no instrument column for a warm-up feature at `lookback = Inf`. | Recipe works with `as_tibble()` first (W1). Teach (WS12). No multi-series reader (horizon, as accepted). |
| B · Actual indicator inputs | Experiment-form pulse reproduces the median across the missing session: `NA` without carry, carried 14 under defaults, matching an independent calculation on all ten sessions and the recorded targets ([task2.txt](evidence/task2.txt)). `input_carried` marks the carried input. Preparation reports `custom`, `bounded`, `input_carry = eligible`, `provider_attested = FALSE`; TTR rows report `verified_adapter`, `provider_version` 0.24.4. | Existing functionality suffices; teach `input_carried` and preparation's limits. |
| C · Held-out candidate evaluation | `candidate_comparison` states per fold which candidate reached the test (`test_run_id`), the held-out score and `no_test` for every alternative; identical after reopening ([task5.txt](evidence/task5.txt)). The two-variant case shows the alternative as `not_selected`/`no_test`. | Resolved by Cut 58. Teach. Revalidate scores after M1 Q3. |
| D · Parameter sensitivity | `as_tibble(sw) |> unnest_wider(feature_params) |> unnest_wider(params)` gives one row per candidate ([task5.txt](evidence/task5.txt) lines 137-152). | Unchanged from Round 3. Agent C2 owns overlap, non-scalar and reopen checks. |

## Revision 65 assessment

Each row is a kind of internal knowledge from the maintainer's brief. "Needed" means the
supported question could not be answered without it on this baseline.

| Internal knowledge | Needed? | Where |
| --- | --- | --- |
| Traverse nested implementation records | Once | Task 6: the promotion's source sweep ID is at `pc$source_sweep$sweep_id` (W6). The bounded promotion print answers the other provenance questions. |
| Extract private attributes | No | Summary carries `withheld` as fields; history metadata through `ledgr_history_info()`. |
| Know handle ownership | Yes, for cleanup | Task 5: live versus reopened `test_runs` (W4, agent C1). |
| Infer relationships from list positions | No | `candidate_comparison` carries `fold_seq` and `test_run_id`. |
| Transfer identity or provenance by hand | Yes | Tasks 1 and 6: run parameters into the pulse; definitions rebuilt from preparation (W2). |
| Parse console output | No | The point hint's fields are `summary(bt, what = "completion")` values. |
| Reconstruct an association ledgr knows | Partly | Task 6: promotion to saved sweep (W6). Task 3 joins are on documented keys and count as ordinary. |
| Read undocumented tables | No | All reads used exported readers. |
| Know an internal representation | Yes, twice | Task 3: stage-specific diagnostic columns documented only in contracts (W3). Tasks 1 and 2: history frames are validated records that refuse or mislabel after dplyr verbs (W1). |

## WS12 handoff: verified shortest examples

Each block ran on the baseline inside the probe named; variable setup is in the probe.

```r
# Task 1 (task1.R): the decision behind the first fill, and the averages that drove it
fill <- ledgr_results(bt, "fills") |> arrange(ts_utc, event_seq) |> slice_head(n = 1)
why  <- ledgr_run_explain(bt, fill$instrument_id)
at   <- why$execution_ts_utc
decision <- why[!is.na(at) & at == fill$ts_utc, ]
info  <- ledgr_run_info(snapshot, bt$run_id)
pulse <- ledgr_pulse_snapshot(exp, ts_utc = decision$ts_utc, params = info$params,
                              feature_params = info$config$feature_params)
ledgr_pulse_features(pulse)   # recomputed from sealed data, not recorded consumption
close(pulse)
```

```r
# Task 2 (task2.R): one read per series, then tibble, then join
ctx <- ledgr_pulse_snapshot(exp, ts_utc = last_session)
cl  <- ledgr_history_frame(ctx, bar = "close", lookback = Inf, layout = "long", min_observations = 0)
up  <- ledgr_history_frame(ctx, feature = "bbands_up", lookback = Inf, layout = "long", min_observations = 0)
aligned <- tibble::as_tibble(cl) |> select(ts_utc, close = value) |>
  left_join(tibble::as_tibble(up) |> select(ts_utc, bbands_up = value), by = "ts_utc")
ledgr_run_preparation(snapshot, run_id)   # kind, provider_version: definitions, not use
```

```r
# Task 3 (task3.R): one rebalance across instruments
why  <- bind_rows(lapply(c("AAA", "BBB", "CCC"), function(id) ledgr_run_explain(bt, id, t_dec)))
size <- ledgr_results(bt, "diagnostics") |> filter(stage == "sizing", decision_ts_utc == t_dec)
#   target_before_risk = requested, target = pre-floor, quantity = rounded, price = sizing mark
cash <- ledgr_results(bt, "reconciliation") |> filter(ts_utc == t_dec)
fill <- ledgr_results(bt, "fills") |> filter(ts_utc %in% why$execution_ts_utc)
```

```r
# Task 4 (task4.R): the refused purchase, its price and the cash
comp <- summary(bt, what = "completion")
why  <- ledgr_run_explain(bt, comp$first_insufficient_cash_instrument_id,
                          comp$first_insufficient_cash_decision_ts_utc)
exec <- ledgr_results(bt, "diagnostics") |>
  filter(stage == "execution", instrument_id == why$instrument_id, decision_ts_utc == why$ts_utc)
cash <- ledgr_results(bt, "reconciliation") |> filter(ts_utc == why$ts_utc)
# A rotation: read the other leg at the same decision, e.g. ledgr_run_explain(bt, "AAA", why$ts_utc)
```

```r
# Task 5 (task5.R): in-sample choice, then the held-out evidence
review <- ledgr_sweep_review(sw, rank_by = desc(sharpe_ratio))
cand   <- ledgr_candidate(review$ranked, 1)          # Q6 form ledgr_candidate(review, 1) is pending M1
wf$candidate_comparison |> filter(selected) |>
  left_join(ledgr_walk_forward_grid(snapshot, wf$session_id),
            by = c("session_id", "params_hash", "feature_params_hash"))
held_out <- ledgr_run_open(snapshot, test_run_id)  # one documented ID from the comparison
```

```r
# Task 6 (task6.R, two processes): a copied file, path only
ledgr_snapshot_list(path)
snapshot <- ledgr_snapshot_open(path, "study", verify = TRUE)
ledgr_run_list(snapshot); ledgr_sweep_list(snapshot); ledgr_walk_forward_list(snapshot)
bt <- ledgr_run_open(snapshot, "promoted")
ledgr_run_explain(bt, "DEMO_01", t_dec); ledgr_promotion_context(bt)
ledgr_run_preparation(snapshot, "promoted"); ledgr_run_strategy(snapshot, "promoted", trust = FALSE)
```

Teach with these: decision versus attempt time; `as_tibble()` before reshaping a history
frame (W1); the stage meanings in diagnostics (W3); recomputed versus recorded indicator
values and what a reopened colleague can rebuild (W2); the other leg of a rotation;
`review$ranked` until M1's Q6 lands (W5); walk-forward as the held-out route (W9);
promote from the saved sweep (W6).

## Evidence index

| File | Content |
| --- | --- |
| [common.R](common.R) | Shared setup: library path from the first argument, masked logging, `check()` witnesses |
| [task1.R](task1.R) · [evidence/task1.txt](evidence/task1.txt) | Crossover first trade, live and reopened |
| [task2.R](task2.R) · [evidence/task2.txt](evidence/task2.txt) | Median across a gap, both carry policies; TTR bands against `TTR::BBands` |
| [task3.R](task3.R) · [evidence/task3.txt](evidence/task3.txt) | Three-instrument rotation with weights, 0.98 invest fraction, 5 bp fee |
| [task4.R](task4.R) · [evidence/task4.txt](evidence/task4.txt) | Zero-fill handoff; four rotation cases (control, sale halted, gap up, buy halted) |
| [task5.R](task5.R) · [evidence/task5.txt](evidence/task5.txt) | Sweep, review, Q6 probe, promotion, extended-snapshot check, walk-forward, reopen, two-variant case |
| [task6.R](task6.R) · [evidence/task6_make.txt](evidence/task6_make.txt) · [evidence/task6_read.txt](evidence/task6_read.txt) | Author process and colleague process on a copied store |
| [history_verbs.R](history_verbs.R) · [evidence/history_verbs.csv](evidence/history_verbs.csv) · [evidence/history_verbs.txt](evidence/history_verbs.txt) | 2 layouts × 10 verbs × 5 operations (W1) |

Every `CHECK PASS` line in the logs is a witness that can fail; all 29 passed.

Reproduction (one process per call; `<lib>` is the audit library, `<scratch>` an empty
folder, `<evidence>` this folder's `evidence/`):

```text
Rscript task1.R <lib> <scratch> <evidence>
Rscript task2.R <lib> <scratch> <evidence>
Rscript task3.R <lib> <scratch> <evidence>
Rscript task4.R <lib> <scratch> <evidence>
Rscript task5.R <lib> <scratch> <evidence>
Rscript task6.R <lib> <scratch> <evidence> make
Rscript task6.R <lib> <scratch> <evidence> read
Rscript history_verbs.R <lib> <scratch> <evidence>
```

## Limits

- Agent exercises, not human participants; they show that a route exists, not that a
  researcher finds it unaided. Help was read from `man/*.Rd` because the audit library
  was installed with `--no-docs`.
- Synthetic and packaged demo data only; no private Sharadar data were used here.
- Walk-forward navigation, resource ownership and promotion provenance (C1), and sweep
  analysis, multi-instrument explanation and indicator discovery (C2) were touched only
  at task level; W4, W6, W7 and W8 are referrals.
- No failed, interrupted or incomplete runs were built for these six tasks; Round 3 and
  the existing tests cover those states.
- Revalidate after M1 integration: task 5 scores and withheld states (Q3), the Q6 call
  (W5), and task 6 on the transitioned durable format (Q5).
