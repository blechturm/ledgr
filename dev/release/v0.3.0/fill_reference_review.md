# Review of the fill reference with several lots, 2027-01-01

Role: record. `p28_fill_reference()` of the private driver set at `7e7e5048b`,
reviewed by a fresh Codex Astra session. The reviewer answered NOT CONFIRMED
against two general claims. The release lead accepts the reference for one use,
the row `walk_forward_private`, and for no other.

| Point | Disposition |
| --- | --- |
| The arithmetic | Right. An independent exact calculation agrees on all 57,600 fills of 600 random sequences; six planted faults are refused |
| Finding 1: with fractional quantities a sale across lots can differ from ledgr's reader in the last digit of the quantity | The effect is a refusal of a right result, never the acceptance of a wrong one. Whole-number quantities add exactly. The study is deterministic, so the trial shows whether the row is affected. If it refuses, the row is deferred or the remedy comes back for confirmation |
| Finding 2: after a partial sale the basis of a flat position can keep about 3e-14 | Does not reach this row: `p28_trade_reference()` takes only the fills, not the basis. The private reconstruction check, which does use it, is on no sheet. It may not be used with this reference before the point is settled |
| Note: the reference repeats ledgr's lot-closing thresholds | Accepted and disclosed. At one million units the threshold is about 2e-10 units. A wrong lot, quantity or price of ordinary size is not hidden |
| Note: the order of carried lots is taken from the record | Accepted and disclosed. A wrong order in the record itself would not be found by this check |

For the v0.3.1 notes: ledgr itself reports about 3e-14 of unrealised result on a
flat position after such sales. It is rounding, with no effect on a decision.

## The review

NOT CONFIRMED

The FIFO arithmetic passed the independent exact tests. Two reproducible discrepancies prevent confirmation against the requested exactness and backward-compatibility requirements.

### Findings

**1. Fractional multi-lot sales can fail the held-out comparison.**

- **Location** — `measure_private/reconstruction-peak.R:160–169,186`, `measure_private/walk-forward.R:63–65,102–108`, `R/lot-accounting.R:787–797,819`, `R/accounting-replay.R:699–725`.
- **Route** — Buy `0.2`, buy `1.00000000000000022`, then sell `0.80000000000000016`. The reference retains the ledger quantity. The public reader sums the FIFO quantities consumed and reports `0.80000000000000004`.
- **Consequence** — `p28_wf_check()` refuses a valid long-only, zero-fee study. Reproduced nine differing sales across three folds. Realised P&L was identical. Two random single runs also exhibited four such quantity differences.
- **Remedy** — Independently accumulate the consumed quantities in FIFO order for the public fill/trade projection, retaining the original quantity for whole exits. Keep the primitive ledger unchanged. A scratch-only implementation passed all five studies exactly.

**2. Single-lot partial sales can change the parent's basis and marked P&L.**

- **Location** — `measure_private/reconstruction-peak.R:176–178,189–192`, formerly line 115.
- **Route** — Buy three at `100.10`, sell one at `100`, then sell two at `100`. The parent explicitly zeroes basis when flat. The candidate leaves `-2.8421709430404007e-14`.
- **Consequence** — Actual reconstruction and the new witness both report positive unrealised P&L of `2.8421709430404007e-14` while flat. The parent reports zero. This changes the binding check's verdict. Across 600 ordinary decimal-price partial-sale sequences, 567 differed from the parent.
- **Remedy** — Decide and enforce one exact flat-basis convention in both accounting and reference, with this regression case. Restoring the parent convention in the reference alone would expose the existing reconstruction discrepancy.

### Notes

- **Economic independence.** The reference calls no ledgr accounting function. Its separate scalar queues correctly select the oldest remaining purchase, quantity and entry price. My independently written rational oracle uses intersections of cumulative purchase and sale intervals, without mutable lot queues.
- **Shared economic rules.** `R/lot-accounting.R:424–439,749–819,850–883` supplies the whole-position exception, remainder and lot-closing thresholds, basis snap and FIFO-order net reduction. The reference reproduces these rules at lines 156–177. A common error in them can pass both implementations.
- **Threshold scale.** At one million units the quantity threshold is approximately `2.22e-10` units, worth `2.22e-7` at a price of 1,000. It can discard genuine sub-threshold fractions or truncate consumption, but cannot conceal an ordinary-sized wrong lot or sale at these scales. The basis threshold similarly affects tiny amounts. Neither guarantees exact zero after cancellation.
- **Rounding order.** The per-lot products, accumulated basis changes, replacement of instrument basis in the total, and compensated fee-adjusted realised sum reproduce `R/lot-accounting.R:793–794,885–902`. These are necessary for exact binary comparison. The total and compensation order already existed in the parent.
- **Carried order.** The reference trusts recorded FIFO order and validates quantities, not acquisition history. A separately reversed opening was detected. When both reference and reported economics used that wrong order, the checker accepted them. Independent prior-fold lot reconciliation would cover this shared-input weakness.
- **Other changes.** Git confirms only this function changed. The second caller, `p28_pnl_reference()`, now accepts top-ups and inherits finding 2. Flat-opening and fill-only reconstruction restrictions, zero-fee walk-forward qualification, cold reads and public drivers remain unchanged.
- **Build limitation.** Reconstruction line 19 hard-codes `5bec69a3`. The supplied `ebc9cb24` build was refused there. I ran the real reconstruction and its unchanged economic comparisons separately, preserving the actual build identity. The implementer's sibling-build result was not independently repeated.
- The implementer's report was read last. Its successful examples are consistent with my passing cases, but do not establish either disputed general claim.

### Checks run

| Check | Result |
|---|---|
| Independent rational FIFO, three hand-made cases | 15/15 fills exact, including same-date activity and carried lots |
| Random integer and binary-fraction FIFO, 600 sequences | 57,600/57,600 fills exact for gross result, basis and net realised total |
| Decimal-price rational comparison, 2,400 fills | Binary rounding differences observed, maximum basis difference `3.49e-10` |
| Seven random single runs, with and without fees | 1,312 fills and 589 sales, exact realised and marked P&L. Four reader quantity differences |
| Four random walk-forward studies, 12 folds | All passed, 558 held-out fills and 251 trades |
| Targeted fractional walk-forward study | Failed, nine quantity differences in three folds |
| Scratch-only quantity projection | All five studies passed exactly |
| LIFO, average cost, dropped partial, reversed carry, moved instrument, ignored fee | All six independently refused |
| Shorts, uncovered sales, invalid fees/sides, inconsistent carried lots | 11/11 refused |
| Parent comparison, complete exits and binary-exact partial sales | 1,200/1,200 identical with flat, named and carried openings, with and without fees |
| Parent comparison, decimal-price partial sales | 33/600 identical for all outputs. Fills and realised totals identical throughout |
| Repository integrity | Correct commit and parent, tracked files unchanged, test materials under `scratch/` |
