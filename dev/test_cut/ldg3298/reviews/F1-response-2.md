# F1 response to round 2

F1's fast time is not reaching the 10 s target. One block got cheaper by
sharing setup. For every other slow block, sharing doesn't apply and the
expensive part is a claim's only fast detector, so it stays. Every oracle and
case is unchanged, and no claim is narrowed.

## Speed

Seconds are from the integrator's quiet-host census and from my loaded-host
measurement after the change, one R process at a time.

| Block | Before s | After s | What happened |
| --- | --- | --- | --- |
| LTB-0216 (test-fold-sweeps-and-walk-forward.R) | 0.94 | 0.79 | Shared setup: the dense run reads a witness_daily copy (bars only, so dense) instead of building its own snapshot. The oracle is unchanged: one ledger replay, and held flags equal to the per-time replay. Preview rerun: all 8 of its faults are detected by LTB-0216. |
| LTB-0209 (sweeps) | 1.58 | 1.52 | Left. The durable run on its own facts snapshot (a disposition and availability) is LCL-0209's only detector, so it can't move to review. Its cost is the run and the independent per-time replay oracle. |
| LTB-0006 (test-fold-entry.R) | 1.25 | 1.15 | Left. The cost is in-memory selector folds and three in-memory sweeps on its own six-bar rising input. That input carries the "higher cap ends higher" case, so no other file setup matches it, and there is no durable run to move. |
| LTB-0600 (test-fold-pulse-seeds.R) | 1.16 | 1.06 | Left. It is the area's one fast pin run (maintainer option 1a). |
| LTB-0983 (sweeps) | 0.85 | 0.80 | Left. The buffer-growth case (1,025 events, just past the 1,024 capacity) is the only growth witness, and it has no durable run. |
| LTB-0613 (entry) | 0.76 | — | Left. 50 refusal cases on a fixture copy. Opening a copy costs about 0.04 s, so sharing saves nothing measurable. |
| LTB-0607 (entry) | 0.75 | — | Left. Its own input carries dividend facts, so no shared snapshot fits. |
| LTB-0606 (entry) | 0.67 | 0.73 | Left. It already builds the shared slice-4 snapshot that LTB-0608 reuses. |

- **Owned fast total after round 2** (loaded host): 13.06 s with debug off and 13.70 s with debug on. The integrator's quiet-host figure before was 12.9 s.
- **Request:** a measured exception for the gap to 10 s, routed to the maintainer in reports/F1.md.

## Round-1 items closed

- **Narrowings:** LCL-0022, LCL-0054 and LCL-0182 are marked "narrowing accepted by the maintainer, 2026-12-02" in the ledger notes. No new narrowing was made.
- **R1-6 (LTB-0945 moved to review for the budget alone):** still open. Round 2's decisions don't settle it, and it remains in reports/F1.md under "Decisions for the maintainer". Moving it back to fast would cost about 2 s, which works against the speed target.
- **Everything else:** closed in round 1. All other round-1 findings addressed to F1 (R1-1, R1-2, R1-4, R1-5, R1-7) are unchanged and still hold.

## Files changed in this round

- tests/testthat/test-fold-sweeps-and-walk-forward.R (LTB-0216 input)
- dev/test_cut/ws52/mapping/sweeps-and-walk-forward.csv (that row's input)
- ledger/F1.csv, preview/F1.csv and reports/F1.md

Verification: test-fold-sweeps-and-walk-forward.R passes with debug off and on (22 of 22), and `tools/generate-claims-index.R` runs clean.

## For the integrator

- Nothing new. The helper renames (`ws42_*`) are yours after this round, as the brief says.
