# Parity check 8: first pass of the 499 whole columns and the two union sweeps (2026-12-30)

Role: record. Release lead. A fresh Codex session, verbatim, local home prefix redacted. Subject: `audit/ws3-ws9-v0.3.0` at `75cdba112` (`dev/audit/ws3_ws9/parity/union_sweeps.md`, `whole_columns.md`, `maintainer_table.md`). Verdict HOLDS WITH LIMITS, three corrections. Note for the reader: of the 303 columns observed and not attributed, the five differences the checker computed independently range from one unit in the last place to a ledger price of 10.5 against 21 and a target of 0 against -5; the 303 are not established to be rounding-size differences.

HOLDS WITH LIMITS

1. **Pin sweeps.** I reran both original recipes on `7f65733f`. All **23 digests** matched the recorded outcomes and the saved digest file, 12 for `witness_prefix_reads_sweep` and 11 for `witness_sweep`. Both reproduced the sorted members and union hash `6bd97ac22251b24d6e6546cfa598607fa8ca8279fdfb1d87d3973026f9886211`. See `pin_parity_34_unions.R:27–52`.

2. **Integrated admission.** Both originals returned `ledgr_strategy_tier3/ledgr_strategy_preflight_error/rlang_error/error/condition` with the same message:

   > Strategy preflight classified this strategy as tier_3, so ledgr will not execute it. Unresolved symbol(s): kept. Reason: kept resolves to user data. Use params or a causal feature. Move external values into `params`, qualify package calls with `pkg::fn()`, or use ledgr's exported helpers. There is no force override on `ledgr_run()` or `ledgr_sweep()`.

   `git log -S` locates the binding rule in `0e07ad5a9` and its activation in `36d210b87`, Cut 52 WS86, LDG-3377 (`tickets.yml:25692`). The integrated path is `R/experiment.R:364` → `R/strategy-identity.R:52–54` → `R/strategy-bindings.R:158`, with the condition class at `R/strategy-preflight.R:499`. The integrated contract says “Tier 3 refuses before registration or candidate execution with `ledgr_strategy_tier3`. There is no force override” and explicitly refuses “implicit captured data” (`inst/design/contracts.md:2832–2841`).
   
   The pin rated the original Tier 2 on ambient RNG and missed `kept`. A control that explicitly read `kept` also passed because pin policy allowed resolved mutable objects (`7f65733f:R/strategy-preflight.R:335–344`), while its published contract named **immutable** captures (`inst/design/contracts.md:2035–2044`). The refusal is a contracted compatibility change. A researcher can carry the required first-pulse values in declared typed state or use causal inputs (`inst/design/contracts.md:1839–1853,2837–2841`). That requires a rewritten recipe. `union_sweeps.md:19–20` gives the earlier precompute substitution zero original-sweep execution credit.

3. **176 attributions.** I matched all **2,575 changed price keys** across the 129 columns to both retained witnesses at binary64 precision. I independently re-imported the fixture bars and ran both installed cost resolvers for **26 columns**: eight each of K18/K21/K23 and two K46. All **1,819 values per build** matched bitwise. Cut 44 LDG-3346/3347 matches pin `R/snapshot_adapters.R:123–127`, `R/cost-model.R:415–432` and integrated `R/snapshot_adapters.R:127–129`, `R/cost-model.R:401–416`.
   
   All **47 K81** ordered name vectors showed the same nine additions and three removals. A fresh sweep on each build reproduced the name changes. Pin `R/sweep.R:390,397–400,416–418` shows the old attributes. Integrated `R/sweep.R:418–419` adds identity/source under Cut 52 LDG-3377, `:414–415,441` supplies seed markers and definitions under Cut 54 LDG-3398, and `:420–421,446–448` supplies the readable record, tier and native cost/risk plans under Cut 55 LDG-3409.

4. **20 unavailable.** The missing endpoint is `failures/run`, `a0-failures-bad/1`, the `strategy/error/fold_exception` row at `2020-01-03T16:00:00Z`. The pin evidence came from storage. The integrated capture skipped diagnostics after the completed-backtest opener refused (`pin_port_all.R:188–199,299–302`). In fresh runs, **both builds stored the row and both openers returned `ledgr_run_not_complete`** (pin `R/run-store.R:1131`, integrated `:1167`). The 20 column comparisons lack a comparable retained endpoint. The capture asymmetry does not establish a product difference in row retention.

5. **303 unresolved.** I found observed differences in **187 numeric, 94 compound and 22 K83** columns. `whole_columns.md:3–13,17–36,62–64` treats the Cut 44 cash link as a hypothesis and the 56 K83 numeric witnesses as partial evidence. It assigns no whole-column owner to the 303. Five independently calculated differences, integrated minus pin:

   | Key | Difference |
   |---|---:|
   | `dense_cost`, partial event 1 cash delta | −5.68434e−14, 1 ULP |
   | `dense_risk_features`, tight event 8 cash delta | +1.36424e−12, 3 ULPs |
   | `final_pulse_trades`, Jan 4 B decision price | +4.83592e−9, 680,595 ULPs |
   | `dense_risk_features`, loose diagnostic 14 target | +5, from −5 to 0 |
   | `s4_acq_held`, event 5 ledger price | −10.5, from 21 to 10.5 |

6. **Reconciliation.** Both historical `port_review.csv` inventories have the same **523** unique keys and differing counts. Removing Check 7’s **24** label columns, covering **716** occurrences, leaves an exact match to the 499 reported keys, with no duplicates or omissions. **176 + 303 + 20 = 499**. See `parity_check7.md:48` and `pin_parity_34_columns.py:258–264`.

7. **Maintainer’s table.** The task 34 matrix explicitly gives all three states for every row (`maintainer_table.md:687–693`). It moves three price kinds to conditional arithmetic, leaves K46 open, keeps K81 structural and adds no agreement credit for missing keys or refused sweeps (`:683–685,695–707`). Release-candidate comparison remains required.

**Corrections**

1. **Wording.** In `union_sweeps.md:11–14`, distinguish the pin scanner’s miss on `kept`, the pin implementation’s Tier 2 policy for resolved mutable objects, and the stricter integrated contract.
2. **Substance.** In `whole_columns.md:63` and `maintainer_table.md:707`, state that the 20 unavailable comparisons pair pin storage with an integrated completed-run reader capture. Both builds retained the failed diagnostic in the fresh check.
3. **Wording.** In `whole_columns.md:58`, cite LDG-3409 at `tickets.yml:27780`. Line 28232 is unrelated.

The checkout stayed unchanged. The excluded private repository and data paths were never opened.