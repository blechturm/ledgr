# Task 4: explain a missing or rejected trade

Build f7ec41ef, installed in `<scratch>/lib`. Public API and installed help only.
Scripts: `<scratch>/task4/cases.R` (all cases; outputs in `task4/out/<case>.txt`),
`task4/extra.R` (reverse lookups, joins, displays), `task4/repro.R` (minimal reproduction).
Width-80 displays for cases 5, 7 and 11: `<scratch>/task4/displays.txt`.

## Fixture

- Sessions Mon 2025-01-06 (D1) to Thu 01-09 (D4), open 14:30 and close 21:00 UTC, declared with
  `ledgr_facts_sessions(knowledge = "assume_effective")`. Bars are stamped at session close.
  Every case passes `valuation_policy = ledgr_valuation_stale()` (default 5 / freeze), so all runs
  are availability-aware. Without declared sessions, supplying a policy refuses with
  `ledgr_availability_sessions_required`. The brief's facts-free fixture cannot run cases 3, 7, 9 or 11.
- Opening: `ledgr_opening(1, positions = c(AAA = 10), cost_basis = c(AAA = 12))`. AAA and BBB
  trade at 12 every day, open and close. `ledgr_cost_zero()`, `ledgr_risk_none()`.
- Strategy: at the D1 decision it returns `flat()` with BBB = 9 and holds otherwise.
  The sale yields $121 and 9 BBB cost $108, leaving $13 of headroom. Base result: both legs filled at
  D2 14:30. Cash ends at $13.
- Each case changes one fact. Case 11 is the exception: it is case 7 plus a different policy, and the
  differing fact is the valuation policy. Contrast runs: 3c (weights with BBB priced),
  7b (AAA halted at D2 instead of missing), 9b (BBB halted at D2), 9c (BBB halted and short of cash
  via a $7 fee), 11b (stop before the decision that would trade) and 11c (case 7 data with the
  default policy).

## Case table (observed)

The first thing a user would try is `print(bt)` and `summary(bt)`. The minimal call is
`ledgr_run_explain(bt, "BBB")` unless the table says otherwise. In the "Who" column, a refusal is
labelled P (primary), S (secondary) or U (unrelated restriction).

| # | Fact varied | print/summary hint | Reason fields shown (BBB, D1 decision) | Identifiable | Who |
|---|---|---|---|---|---|
| 1 | strategy `ctx$hold()` | none (refusals 0) | target_before = target_after = 0 = quantity; outcome `no_action`, reason `no_target_change`, execution_ts NA | yes | - |
| 2 | explicit target = current (AAA 10, BBB 0) | none | Identical to case 1 in every field. Explain cannot tell "held" from "requested the same" | yes (no trade). Hold vs restate: no | - |
| 3 | BBB has no close at D1, weights sizing | none. Summary: "Evidenced decisions 1", "Decisions with unavailable intent: 4", coverage N/A, requested value 0. No sizing_unavailable count | **explain: `no_action` / `no_target_change`**, target_before 0, mark_source `missing`. Diagnostics hold the real reason: sizing row and decision row `reason_code = sizing_unavailable` | partly: explain hides it, diagnostics show it | U |
| 3c | control: weights with BBB priced | coverage 99.17% | sizing row `sizing_rounded` 9.075 to 9; filled | yes | - |
| 4 | `ledgr_risk_max_weight(0.5)` | none. Summary: "Quantity steps: whole units (default)" | target_before 9, **target_after 5.041667**, `filled`, resulting 5.041667. No risk-stage diagnostic row and no reason code names the cap | partly: before and after are visible, the step is not named | U |
| 5 | BBB open 14 at D2 (gap) | "Cash refusals (insufficient_cash): 1 See ledgr_results(bt, "diagnostics")" | `no_fill`, `insufficient_cash`, execution_ts D2 14:30. Execution diagnostic price 14 x 9 = 126 vs reconciliation virtual_final_cash 121 | yes (arithmetic reconstructed) | P |
| 6 | `ledgr_cost_fixed_fee(7)` | refusals 1 | `no_fill`, `insufficient_cash`, price 12. Reconciliation virtual_final_cash 114 vs intended exposure 108 *looks affordable*. The $7 buy fee appears nowhere in the refusal evidence | partly: needs the cost model to rebuild 108 + 7 > 114 | P |
| 7 | AAA has no bar at D2 open | refusals 1 | BBB: `no_fill`, `insufficient_cash` (reasons `insufficient_cash` only). AAA's own row: `execution_bar_missing`. Nothing on BBB's row points to AAA | partly: only by also reading AAA or the diagnostics at the same execution_ts | **S, counted as P** |
| 7b | AAA halted at D2 | refusals 1 | AAA `trading_halted`. BBB `insufficient_cash`, counted 1 | same as 7 | S, counted as P |
| 8 | BBB 14 at close and open | refusals 1 | `no_fill`, `insufficient_cash`. Reconciliation intended 126 > 121 is already visible at the decision | yes | P |
| 9 | BBB has no bar at D2 open | none (refusals 0) | `no_fill`, `execution_bar_missing`, execution_ts D2 14:30. AAA sold and cash 121 sat idle | yes | U |
| 9b/9c | BBB halted (9c also short) | refusals 0 | 9b `trading_halted`. 9c reasons `trading_halted\|insufficient_cash`, primary `trading_halted`, count 0 | yes | U, S correctly not counted |
| 10 | rotation decided at D4 (last bar) | none | D4 row: `no_fill`, `final_pulse_no_execution`, execution_ts NA. Completion "Last Executed: unknown" | yes | - |
| 11 | case 7 + `ledgr_valuation_stale(0, "refuse")` | print: "Valuation: STOPPED - 1 holding without a permissible mark at 2025-01-07T21:00:00Z (AAA); the run is INCOMPLETE (valuation_horizon_exhausted)". Prefix metrics. **Refusals 1** | BBB D1 row as in case 7 (`insufficient_cash`). completion_status INCOMPLETE, complete_performance FALSE. Diagnostics: valuation `stopped` row with detail (mark_age 1, permissible FALSE, contribution 120) | yes for the stop, partly for BBB (as 7) | S, counted as P |
| 11b | stop at D2 before the D3 decision that would trade | STOPPED line, refusals 0 | Explain BBB has 1 row (D1, no_target_change). `ledgr_run_explain(bt, "BBB", D3 21:00)` gives `ledgr_run_explanation_unavailable` "No retained decision trace exists...". This is the same message as a mistyped timestamp | partly: the stop is clear, but the missing decision is only inferred from the achieved window | - |
| 12 | strategy errors at the D3 decision | `ledgr_run()` raises `ledgr_strategy_error` (names ts and original error). No bt | `ledgr_run_open()` refuses (`ledgr_run_not_complete`: "Use ledgr_run_info()"). run_info "Diagnostics:" repeats the error. `ledgr_run_list()` shows FAILED with NA equity. The D1 rotation and D2 fills are not inspectable (rollback) | yes for the failure. Earlier trades: no evidence | - |

## Primary vs secondary cash refusal (case 7 focus)

- Observed: when the funding sale fails (bar missing in 7, halt in 7b), BBB is labelled primary
  `insufficient_cash` with no secondary segment. `insufficient_cash_count` rises to 1, and print,
  summary and completion all show "Cash refusals (insufficient_cash): 1". With an own halt and a
  shortfall (9c), the row is `trading_halted|insufficient_cash` and the count is 0.
- So the count follows contracts.md (Completion And Valuation Disclosure, the count bullet) to the
  letter: the exemption covers only a same-row `trading_halted|insufficient_cash`. But a refusal
  *caused by another leg's failure* reads exactly like a real shortage (cases 5, 6 and 8).
  Without the other leg, case 7 and case 5 look the same in BBB's explanation and in the count.
- To tell them apart: list the diagnostics execution rows at the same `execution_ts_utc` (both legs)
  and read reconciliation. In case 7, `virtual_final_cash` is 1 and `actual_gross_exposure` is 120 (AAA
  still held). In case 5 they are 121 and 0. Inference: an INCOMPLETE run (11) also carries a counted
  refusal that is secondary to the held name that stopped it.
- Single-instrument explanation loses the other leg in every rotation case. BBB's row has no
  field for the funding sale, its proceeds or its failure.

## Decision and execution relationship

- Decision to attempt works: `ledgr_run_explain(bt, "BBB", as.POSIXct("2025-01-06 21:00:00", tz = "UTC"))`
  returns `execution_ts_utc` 2025-01-07 14:30 (or NA for no_action and final-pulse refusals).
- The timestamp must be the exact decision instant (session close). `"2025-01-06"` and the
  execution instant both give `ledgr_run_explanation_unavailable` "No retained decision trace
  exists for that instrument and timestamp". That is the same message as a decision after a stop (11b).
  There is no hint of the nearest decision.
- Attempt to decision works as documented: `at <- why$execution_ts_utc; why[!is.na(at) & at == t, ]`
  gives one row per instrument. Getting both legs needs one explain call per instrument plus `rbind`, or
  `dg[dg$stage == "execution" & dg$execution_ts_utc == t, ]` on diagnostics. Diagnostics carry
  `decision_ts_utc`, `execution_ts_utc`, `price`, `target` and `quantity`.
- Fill to decision: fills have `ts_utc` (execution) and `recording_pulse_ts_utc` but no decision time.
  `merge(fills, execution diagnostics, by = "event_seq")` recovers `decision_ts_utc`, and refused rows
  have `event_seq` NA. This join is inferred, not documented.
- Ordering (observed): when the sale fills and the purchase is refused (5, 6, 8, 9), the BBB refusal
  has a lower `diagnostic_seq` than the AAA fill, even though the refusal used the sale proceeds (121
  or 114). Reading in sequence order suggests the purchase was tried first.

## Reconciliation

- `ledgr_results(bt, "reconciliation")`: one row per decision pulse, stamped at the decision ts,
  with `cash_before`, `virtual_final_cash`, `recorded_final_cash`, `intended`, `post_risk` and
  `actual_gross_exposure` (basis `decision_mark_gross`).
- **The documented join `c("run_id", "diagnostic_seq")` matches 0 execution rows in every case.**
  The reconciliation `diagnostic_seq` is that of the `affordability_reconciled` marker row (detail NULL).
  So the join only pairs the reconciliation with its own marker. The join that works is execution
  rows `decision_ts_utc` = reconciliation `ts_utc` (inferred).
- The amounts are enough for cases 5, 7 and 8: cash after the sale against price x target. They mislead in
  case 6, where cash 114 exceeds intended 108 at decision marks and the fee is not recorded. Case 4 shows
  intended 108 against post-risk 60.5, which quantifies the cap but does not name it.

## Defects and evidence-integrity findings (reproduction: `<scratch>/task4/repro.R`, output `task4/out/repro.txt`)

1. A secondary shortfall is counted as a primary cash refusal (cases 7, 7b, 11). This conforms to the contract
   as written, so it is a contract gap, not a code defect. Fix in one line: mark a refusal whose shortfall
   comes from a failed same-attempt sale as secondary, or link it to that sale.
2. Explain overwrites a recorded reason (case 3). Diagnostics record `sizing_unavailable` but explain
   returns `no_action`/`no_target_change`, which the contract allows as an explain-time default. The
   23-column explanation has no field for a decision-stage reason other than a restriction. Fix: expose
   the decision row's `reason_code`.
3. Risk output and its disclosure (case 4). `ledgr_risk_max_weight()` yields 5.041667 shares, which
   fill. `summary(bt)` still prints "Quantity steps: whole units (default)", and no diagnostic names the
   risk step. Fractional raw targets are documented as executed "as given". Whether risk output counts
   as a raw target is not stated in help (inference). Fix: disclose fractional risk output, or record
   the risk step.
4. The documented diagnostics-to-reconciliation join key (`ledgr_results` help, Details) reaches no
   execution or refusal row. Fix: document `decision_ts_utc`, or give reconciliation a key to the refused rows.
5. Display: at width 80, `print(ledgr_run_explain(...))` moves `execution_outcome` and
   `execution_reason` into "3 more variables". The reason is not visible without `as_tibble`/`as.data.frame`.
   The print(bt) cash line points to `ledgr_results(bt, "diagnostics")`, not to `ledgr_run_explain()`.
   Three print(bt) lines exceed 80 characters (see displays.txt).
6. Failed run (case 12): no decision or fill evidence survives, because the contract rolls the run back.
   All the researcher has is the error message with ts and instrument list. Not a defect. Recorded as a limit.

## Minimum public-API sequence that worked best

```r
print(bt)                                       # Cash refusals line, STOPPED/INCOMPLETE line
why <- tibble::as_tibble(ledgr_run_explain(bt, "BBB"))   # as_tibble: reason columns visible
why[, c("ts_utc", "target_before_risk", "target_after_risk", "execution_ts_utc",
        "execution_outcome", "execution_reason", "execution_reasons", "mark_source")]
dg <- ledgr_results(bt, "diagnostics")          # other leg + decision-stage reasons
t  <- why$execution_ts_utc[1]
dg[dg$stage == "execution" & !is.na(dg$execution_ts_utc) & dg$execution_ts_utc == t,
   c("instrument_id", "outcome", "reason_code", "reasons", "target", "price")]
dg[dg$stage %in% c("sizing", "decision", "risk", "valuation") & dg$instrument_id == "BBB",
   c("ts_utc", "stage", "reason_code", "target_before_risk", "target_after_risk")]
rc <- ledgr_results(bt, "reconciliation")       # join on decision_ts_utc, not diagnostic_seq
rc[rc$ts_utc == why$ts_utc[1], c("cash_before", "virtual_final_cash", "intended_gross_exposure", "actual_gross_exposure")]
ledgr_run_completion(bt)                         # status, stop reason, achieved window
```

Without the diagnostics step, cases 3, 4 (step name), 6 (fee) and 7 (the other leg) cannot be
explained. With it, every case except 12's earlier trades is explained from recorded evidence.
Some amounts still have to be rebuilt by arithmetic: required cash, and the fee from the cost model.
