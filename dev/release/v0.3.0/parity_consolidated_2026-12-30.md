# Parity: consolidated result and unpriced obligations (2026-12-30)

Role: decision paper for the maintainer. Release lead, 2026-12-30, 13:50.
He asked for "the consolidated results and remaining unpriced obligations
before expanding the investigation further". Nothing has been expanded.

**Standing.** The comparisons are WS3/WS9's (audit `16b918a68`). The sixth
independent check recomputed every count from row-level evidence and found
the conclusion overstated in three places; WS3/WS9 corrected them and a
second session confirmed the corrections (`parity_check6.md`). The paper
below the line is a first draft by a fresh Codex session from those
documents. The release lead checked its headline numbers against the check
and the confirmation (139, 54 and 40 in the walk-forward comparison; 11,000
port records after removing 82 all-missing columns; the largest downstream
difference at a relative 5.8e-8; 16 withheld rates; four opened runs) and
did not check the remaining figures line by line.

## The release lead's reading

1. **No difference with economic weight has been found without an owner.**
   The largest value that differs from the old engine without a proven
   cause differs at the eighth significant digit.
2. **But "probably the price rule" is not proof.** 139 downstream values
   and 54 seed fields differ from the old engine with a likely and
   unverified cause. Under "no parity relaxation" they stay open until a
   replay and a seed check close them, or the maintainer disposes of them.
3. **Between the earlier compared build and the integrated build** only
   two things changed for a researcher, both verified against their
   commits: four incomplete runs now open (Cut 61), and incomplete sweeps
   withhold volatility and Sharpe ratio (Cut 64).
4. **Coverage is still partial.** 523 port columns have no complete
   attribution, and the internal assertions and unported recipes are not
   compared at all.

## Recommendation on the unpriced obligations

| Group | Obligations | Recommendation |
| --- | --- | --- |
| Close the unproven differences | The walk-forward replay (opening, cost chain, fold carry); the seed rule; the K83 prices and targets; the K3/K4 reader check; the label regeneration | Authorize now. Small to medium each, Codex work under WS3/WS9's review, in parallel with the campaign preparation |
| Owed in any case | Applicability to the release candidate after the remaining product changes | Already owed; scheduled after the integrated candidate exists |
| Large, coverage rather than a known difference | The 523 port columns; the internal assertions and unported recipes; missing endpoints and worker evidence; the two original union sweeps | Ask WS3/WS9 to price them in hours with the smallest evidence for each, and decide then. Until decided they are stated as coverage limits, not as agreement |

Sizes in the draft's table are the drafter's words (small, medium, large),
not estimates by the owner.

---

# ledgr v0.3.0 parity decision paper

*First draft for the release lead to check and sign.*

## Answer

Yes. Against the pin, the old engine at `7f65733f`, the integrated build has 139 changed walk-forward values with no proven cause. (D, R, S)  
Both development builds give the same changed values. Another 54 seed fields differ and have a provisional owner. (D, R)  
The two researcher-visible changes between the development builds have verified owners. The compared evidence revealed no further unowned change between those builds. (I, R, S)  
Agreement is established for the values actually compared. Whole-column attribution, missing evidence and untested behaviour leave release-wide parity open. (M, R, S)  
Parity remains near-critical. No relaxation or acceptance of gaps was granted. The applicable comparison on the joint Cut 64 release candidate is still owed. (A and the maintainer’s quoted instruction)

## What was compared

| Comparison | Independently established agreement | Attributed difference and owner | Difference without a proven owner | Unavailable | Untested |
|---|---|---|---|---|---|
| Port of 155 workloads, pin to integrated (I, M, R, S) | Full value count unknown. 11,000 records match. The opening checks confirm actual values in 142 columns. | 2,248 column records with named owners. The audit cites Cuts 44, 52, 54, 55, 57, 58, 61 and 64 across its evidence. | No separate total for confirmed differences within the open columns. | 2,480 column records | 523 whole-column attributions |
| Direct 1. Stored values and union evidence (D, I, M, S) | 2,358 with the earlier build. 3,243 with integrated. | 1,910 on each build. Cut 44 owns 1,908 economic values. Cut 55 owns 2 precompute union differences. | 0 in the compared evidence | 15,179 earlier. 14,081 integrated. | 0 within the stored-field inventory. Original sweeps remain open. |
| Direct 2. Durable recovery (D, M, S) | 206 on each build | 0 | 0 | 0 within scope | 0 within scope |
| Direct 3. Recorded walk-forward selection (D, R, S) | 1,554 | 40 prices, Cut 44 | 139 downstream values and 54 seed fields. Cut 54 is provisional for the seeds. | 530 | 0 inventoried fields left untested. The cause checks are owed. |
| Direct 4. Actual two-worker traces (D, M, S) | 1,132 | 205, Cut 44. They comprise 179 profit-and-loss values and 26 prices. | 0 in the compared evidence | 46,146 pin fields | 0 within the field inventory. Effects of tracing on private behaviour are untested. |
| Earlier `40343f75` to integrated `5bec69a3e` (I, R, S) | 530,473 capture values and 76,540 export fields. Separately, 15,965 port records and 151 run outcomes match. | Cut 61 opens 4 runs. Cut 64 withholds 16 rates, 8 repeated in exports. The same changes account for 20 port records. Cut 64 also owns the schema 137 format changes. | 0 found in the compared evidence | 134 one-sided export fields, 368 port records and 2,067 opening fields unavailable through the earlier reader | 0 in these inventories |

**Both missing earns no agreement.** The separate counts are 82 port columns, 566 earlier and 897 integrated stored cells or union entries, 46 recovery fields on each build, 762 walk-forward fields, 176 worker fields, and 127,078 capture plus 15,242 export fields between builds. These populations overlap. (D, I, M, R, S)

## The two changes between the builds

Four `INCOMPLETE` runs that previously refused to open now open when the reader can prove the bound snapshot, the exact equity timestamp prefix and the recorded stop. (I, S)  
**Owner.** Cut 61, LDG-3444. (I, S)  
**Verification.** Check six matched the exact refusal to the code change and checked shared values across 10 equity rows, 6 ledger rows, 49 diagnostic rows and 4 completion rows. (I, S)

Incomplete `fe_declared` sweep candidates now withhold 8 volatility and 8 Sharpe ratio values. Annualized return was already missing in all 8 cases. (I, S)  
**Owner.** Cut 64, LDG-3448. (I, S)  
**Verification.** Check six joined the 16 changed cells to the incomplete candidate status and checked the ticket’s rule for reporting rates. (I, S)

## Differences against the pin without a proven cause

- **139 walk-forward values.** They include 39 equity, 4 ledger, 60 reconciliation and 36 score fields. Both builds still selected `large` in both folds. The largest relative change was about 0.00000576%, an absolute change of 0.000000000489 in first-fold training annualized return for `large`. The price changes were reproduced. The opening, costs and carry that would establish the downstream cause were never replayed. (D, R, L)
- **54 seed fields.** Six seeds recur across those fields. Cut 54, LDG-3398, is the proposed owner. The strategy uses fixed quantities and makes no random draws, so the seed change cannot explain this fixture’s economics. Neither seed rule was regenerated for this comparison. (D, R, S)
- **523 port columns on each build.** There are 362 open numeric, label or payload checks and 161 checks of compound values or row positions. Some prices have exact evidence for particular rows. Some compound values were checked only in part. The record leaves whole-column causes open, including the remaining 26 K83 prices and 4 targets. (I, M, R, D)
- **Other limits.** The K3/K4 reader outputs still need a head-to-head check. Missing endpoints, 595 original deltas, missing worker records and the writer identity of the `failures` and `s2_cost_chain` stores are evidence gaps. The worker control established agreement on 2,582 retained public values. Scheduling, evaluation order and transient private state remain untested. (D, M, S)

## Union hashes

- **Ten non-empty occurrences independently repeated.** The repeat covered 4 `fe_bar_native`, 4 `fe_declared` and 2 `dense_risk_features` occurrences, with separate worker-count runs. Each engine reproduced its own hashes. The declared feature sets agreed, while the fingerprints and hash rules differed. (C)
- **Two non-empty original occurrences remain uncompared as sweeps.** For `witness_prefix_reads_sweep` and `witness_sweep`, public precompute used the original bars, declarations and grid with `hold` substituted. Check six repeated this on all three builds. It reproduced the pin records and found changed members and hashes on both current builds, under Cut 55, LDG-3404, with LDG-3397 covering indicator parameters. Neither original sweep ran. (D, M, S)
- **45 other occurrences were empty on the pin.** Current counterparts are unavailable. The empty-set control is separate. The lead’s earlier note says the builds hash an empty union alike. The later audit reports a different current empty-set control. The sources establish reproduction of each build’s own endpoint and do not resolve the wording about equality across builds. (C, D, M, S)

## Unpriced obligations

Sizes are draft estimates. The hours in M cover the earlier comparison designs only. Those estimates were 1–2 hours of preparation and review for selection and 2–4 hours each for stored reads and worker traces. (M)

| Obligation | What it would establish | Smallest way to do it | Rough size | Release claim that depends on it |
|---|---|---|---|---|
| Direct 3 opening, cost chain and fold carry (D, R) | Cause of the 139 changed values | Extend the existing exact replay for the recorded fixture and require both engines’ values to reproduce. | Medium | Exact walk-forward attribution |
| Seed rule (D, R) | Whether Cut 54 explains all 54 fields | Regenerate the 6 seeds from each engine’s recorded inputs and join them to the score fields. | Small | Exact seed attribution |
| 523 port columns (I, M, R) | Which comparisons agree and which rules explain residual differences | Match rows and compare values first. Replay residual prices, cash deltas and targets. Check compound values and row positions. | Large | Whole-port parity and attribution |
| K3/K4 readers (C, M) | Whether both readers apply the inherited running maximum and drawdown rules | Compare both readers against the same recorded equity rows. Derive the pin’s columns from stored equity where necessary. | Small | Parity of those reader outputs |
| K115/K117/K118 labels (M, C) | Whether the labels follow each engine’s own rule | Regenerate labels from original inputs and join the retained returns and trades. | Small | Exact candidate-label attribution |
| K83 prices and targets (D, M) | Cause of the remaining 26 prices and 4 targets | Trace prices to input bars and targets to recorded decisions under each rule. | Medium | Complete diagnostic-value attribution |
| Internal assertions and unported recipes (M, C) | Which recorded behaviours are preserved | Reuse current tests and add focused comparisons for the recorded assertions they miss. Preserve the original inputs. | Large | Parity for those paths |
| Missing endpoints, deltas and worker evidence (D, M, S) | Whether additional original values can be compared | Locate original records, read by key and retain any remaining absence. Use focused observations for worker effects only where the required reference evidence exists. | Large | Broader stored-value or worker parity |
| Original union sweeps (D, M, S) | The 2 actual sweep outcomes and their hashes | Recover faithful strategies and run the original recipes under the digest gate. The substitute already supplies the precompute evidence. | Medium | Original-sweep union coverage |
| Later joint Cut 64 release candidate (A, M, D) | Which findings apply to the release candidate | Check which evidence the candidate changes invalidate. Repeat affected comparisons on the exact candidate, including the applicable selection, worker and crossover checks. | Medium | **Yes.** Candidate parity qualification remains owed. |

## What the independent checks say about confidence

- **One.** The bounds let ordinary defects pass. The restart refusal came from the port’s parameter repair. Omitted projections and recoverable identity inputs weakened the original coverage claims. (C)
- **Two.** Exact replay reproduced the saved rows. Its claim of independent proof fell because it reused quantities, copied reasons, counted paired absences and could compare stale targets. (C)
- **Three.** The repairs caught the earlier planted defects and verified literal quantities and the locator checks. A delta-only defect still passed. Bound-only attribution, grid-aligned labels, reader and diagnostic gaps, and stale counts kept the table open. (C)
- **Four.** The supplied record refers to five checks before the integrated review, but contains no separate fourth report. Its findings cannot be assigned from that record. (C)
- **Five.** The repairs largely held. The check corrected overlap counts and credit for pre-existing differences, linked quantities and deltas to their witnesses, and identified inherited LDG-302 ownership for K3/K4. M also says ownership is unestablished in its structural section. The reader comparison stays open in both accounts. (C, M)
- **Six.** It confirmed the opening and rate owners, reproduced the keyed counts and detected planted changes. It also exposed overclaimed port agreement and unsupported walk-forward and seed ownership. The follow-up explicitly supersedes those earlier classifications and reruns the saved comparisons. Check six found no further unowned change between the development builds within the evidence it checked. (S, R)

**Source key.** M `maintainer_table.md` · I `integrated_comparison.md` · D `direct_comparisons.md` · R `integrated_review_answer_2.md` · L `comparison3_downstream_largest.csv`  
C `parity_table_check.md` · S `parity_check6_codex.md` · A `maintainer_decisions_2026-12-30.md`, first message §5 and eleventh message §2