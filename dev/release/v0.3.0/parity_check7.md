# Parity check 7: the five targeted investigations and the pricing of the larger group (2026-12-30)

Role: record. Release lead. A fresh Codex session, verbatim, local home prefix redacted. Subject: `audit/ws3-ws9-v0.3.0`
at `3e355a411` (`dev/audit/ws3_ws9/parity/targeted_investigations.md`, `remaining_pricing.md`). Verdict HOLDS WITH LIMITS,
four corrections; the owner reports them applied at `553c1a8ca` (focused confirmation follows in a later section).

HOLDS WITH LIMITS

1. **Walk-forward.** All **139 values matched bit for bit on each build** after parsing the stored decimal values as binary64. That is 278 checks across 39 equity, 4 ledger, 60 reconciliation and 36 score fields. The fixture has only two folds. I checked the first and last equity rows of both test folds. The largest relative change was **5.7566653e-8**, for fold 1 `large` training annualized return.

   Cut 44 matches the code. The pin rounds imported OHLC and the booked fill to eight decimals. Integrated keeps full precision. Both calculate the notional fee on the spread-adjusted price before booking. See `7f65733f:R/snapshot_adapters.R:123–127` and `R/cost-model.R:415–432`, and `5bec69a3e:R/snapshot_adapters.R:127–129,153–156` and `R/cost-model.R:401–416`. LDG-3346 changed import and LDG-3347 changed booking.

   The replay uses the authored $5,000 opening, books the two recorded test buys through the cost chain, and derives fold 2 opening cash, quantities and unit basis from fold 1. I checked both carried lots and their zero fees against the stored rows. For training, it infers two buys at the second open from fixed targets: 2 and 1 for `small`, 6 and 3 for `large`. Those four training runs account for **24** of the changed scores. Reversing the inferred fill order for fold 2 `small` still matched all 139 values on both builds. The arithmetic establishes a conditional Cut 44 attribution. The historical training fill order remains unverified.

2. **Seeds.** I regenerated **six seeds per build**, matching **54/54 fields per build**. The pin salts the draw with the unseeded candidate key. Cut 52 LDG-3378 moved to parameter coordinates, and Cut 54 LDG-3394/3398 uses the two admitted fingerprints with fold and role. Task 31’s claim about randomness came from reading the strategy. My separate master-seed 3 versus 4 runs changed all six draws on each build and preserved all 54 score values, both winners, 10 test equity rows and 4 ledger rows per build.

3. **K83.** The consolidated remainder is exactly **26 prices and 4 target fields**. Fourteen `s3_missing_sweep` and 12 `fe_declared` prices match the last nonmissing close, rounded on the pin only, under LDG-3346. All four final no-fill target fields match `min(30, 0.3 × equity / 108)` using each sweep’s own retained equity. The committed decision is a separate witness under LDG-3346/3347. With the 26 previously traced prices, the total is **52 prices and 4 targets**. The 22 whole payloads remain open.

4. **K3/K4.** I reevaluated the installed `7f65733f` and `5bec69a3e` projection expressions on **5,027 identical pin equity rows per field**. Every result matched. Both use `cummax(equity)` and `equity / running_max − 1` (`R/backtest-results.R:287–289`). On their own inputs, all **1,802 retained integrated outputs per field** matched the rule. K3 had **540 agreements and 1,262 differences**, and K4 had **675 agreements and 1,127 differences**. All 1,338 changed equity inputs already had keyed Cut 44 attribution. The **3,225 unavailable integrated endpoints per field** leave own-input output parity open at those keys. The expression check did not exercise live handles.

5. **Labels.** The original grids regenerated **two labels per build** on `7f65733f` and `5bec69a3e`. All **716 occurrences per build** matched exactly after joining by typed settings and row keys: **16 K115, 360 K117 and 340 K118**. Archived `40343f75` labels also matched integrated at those keys. Cut 58 LDG-3437 owns the label change. These joins cover all **24 label columns** in the historical 523-column inventory.

6. **Attribution and coverage.** I found no additional unowned changed value in the five checked populations. The 24 training scores are consistent with the inferred fills and exactly reproduced under that event model. The observed 523-column differences and changed refusals remain distinct from missing evidence and unexecuted recipes. Task 31’s pricing makes that distinction. The consolidated paper’s umbrella description of the four priced groups as coverage needs correction.

7. **Pricing.** I opened the cited reusable evidence for all four groups. The ranges are planning estimates, with genuine overlap and no measured combined total.

   - **Whole columns — 8–14 h / 25–70 min.** The same **523 keys** are open in the historical inventories of both builds. Reuse the **24 verified label columns** and the numeric witnesses in the **22 K83 payloads**. Compare only residual keys in the **316 numeric, 141 compound and 20 shifted** columns. This is sufficient to explain the compared columns or list their residue. Release-wide attribution still needs candidate qualification.
   - **Internal assertions and unported recipes — 18–32 h / 60–180 min.** The map and path evidence support **2 covered, 17 partial and 44 uncovered**. One original fixture per missing assertion is the smallest useful unit. The **10 captured-environment strategies and 2 retired controls** need explicit dispositions. The claim is preservation where witnessed and an explicit account of changed contracts.
   - **Endpoints, deltas and workers — 8–16 h / 30–100 min.** The inventories and recovery evidence support **530 walk-forward gaps, 595 remaining deltas** after eight recovery matches, and **46,146 missing pin worker fields**. Locate and establish provenance first. Compare deltas only when the event’s before and after positions are available. The **2,582** public tracing matches support retained public outputs. Actual worker parity requires worker records. The estimate buys feasibility and coverage of recovered keys.
   - **Original union sweeps — 2–4 h / 5–20 min.** The census, pin checks and integrated members establish **2 changed precompute unions** and **45 unavailable current counterparts** in this comparison. Share the original-strategy admission check with the recipe work. If admitted, the two unchanged sweeps are the smallest sufficient execution check for consumed members, hashes and keyed outputs. A refusal establishes the admission outcome and leaves sweep execution open.

**Corrections**

1. **Wording.** Describe the 24 changed training scores as exact conditional replays. Distinguish the assumed training events from the checked test opening, cost chain and carry.
2. **Wording.** Describe task 31’s randomness conclusion as source inspection. Record the separate seed-variation execution and its checked outputs as additional evidence.
3. **Substance.** Close the 24 verified label columns in the pricing inventory after the key reconciliation. Keep K83 whole-payload attribution open despite the 56 numeric witnesses.
4. **Substance.** Correct the consolidated classification of the 523 observed column differences. Share admission and record discovery across the overlapping estimates, and scope release claims to verified keys until the mandatory release-candidate comparison.

Audit outputs stayed in the scratch workspace. The excluded paths were not opened.
---

## Focused confirmation of the four corrections (audit `553c1a8ca`, same checker, 2026-12-30)

CONFIRMED WITH NOTES

1. **Walk-forward resolved.** I counted 139 reproduced fields per build: 24 conditional training scores and 115 checked test fields (39 equity, 4 ledger, 60 reconciliation, 12 scores). Historical training fills and their order remain unverified.
2. **Seed evidence partly resolved, citation only.** Check 7 confirms that seeds 3 and 4 changed all six draws per build while preserving 54 scores, two winners, ten test equity rows and four ledger rows. The audit cites `parity_check7_codex.md`. The supplied record is `parity_check7.md`.
3. **Column closure resolved.** I matched all 24 label columns to 716 keyed occurrences on each build. Only those columns closed. The same 523 − 24 = 499 keys remain on both builds: 316 numeric, 141 compound, 20 shifted diagnostics and all 22 K83 payloads.
4. **Classification and pricing resolved.** The 523 are observed differences. Shared admission and discovery are charged once, under assertions and recipes. Claims apply to verified keys or assertions, and release-candidate comparison remains mandatory.

The diff contains no other substantive changes. It gives no agreement credit to either unresolved differences or historical coverage gaps. All six requested attributes are present across the maintainer’s table and its linked pricing notes.

| Group | Smallest sufficient investigation | Prep / run | Reusable evidence | Incremental assurance | Release claim | Classification |
|---|---|---|---|---|---|---|
| 499 columns | Compare residual keys and typed members | 7–12 h / 20–60 min | Prior replay, K83 traces | Explain differences or list residue | Attribution at verified port keys | Unresolved observed differences |
| Assertions and recipes | One original fixture per missing assertion, disposition blocked recipes | 18–32 h / 60–180 min | Assertion map, path checks, recipe list | Witness, contract change or explicit gap | Failure, recovery, state and scheduling at witnessed assertions | Historical gaps, with changed refusals tracked separately |
| Endpoints, deltas and workers | Read recovered keys, join adjacent positions, probe worker-record recovery | 6–12 h / 25–85 min | Key inventories, recovery joins, public traces | Verify recovered values and actual worker records | Stored economics, position changes and worker parity at verified keys | Historical coverage limits |
| Two union sweeps | Run admitted originals, compare members, hashes and keyed outputs | 1–2 h / 3–10 min | Census, pin checks, integrated members | Observe features actually consumed | Consumed unions, hashes and output parity at verified keys | Execution coverage gap, with precompute differences already attributed |