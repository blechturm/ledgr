# WS10 rounding and decision-price cash cap

Synthetic numeric evidence, 2026-12-11, Windows R 4.6.1 and Ubuntu 24.04
WSL R 4.6.0. No production code, persisted format or test changed. The
separate [Windows probes](probe_findings.md) exercised native price and
raw-position behavior; this spike did not install a fractional helper.

- **Quantity grid:** 39,022 cases matched an independent integer/rational
  binary64 oracle byte for byte on both platforms. This covers the
  `(2^52 - 2) / 10^d` boundary for `d = 1..7`, signed zero, malformed
  inputs, adjacent doubles, and large quantities. Suppressing upward
  correction failed 892 cases (including 0.29 at a 0.01 step).
- **Decision-price cash cap:** 20,980 cases matched a separate rational
  oracle on both platforms; a scratch rerun reproduced the records. The
  candidate selects the largest safe grid amount whose binary64 cost fits.
  The quotient-only mutation overspent in 632 cases and undersized 654.
  A local check fell back to bounded search in 82 cases, 10 with normal
  budgets. The observed one-neighbor shortcut alone is insufficient.
- **Detecting examples:** at 0.01, budget 0.0013 must size 0.12, not 0.13.
  At 0.09, budget 0.009 can size 0.1 even when division rounds below 0.1.
  Adding a nominal 0.1 to a holding of 1 and subtracting the original
  holding gives 0.10000000000000009 on both platforms: testing a nominal
  increment is not a test of the final fold delta. This last result is a
  witness for the open implementation, not evidence that the cash-cap
  prototype already tested held positions.
- **Default:** 35 synthetic whole-unit inputs remained bit-identical;
  a Windows installed-package probe confirmed both native sizing verbs
  return 35 for 0.35 at 0.01. No new guard was applied to that branch.

Local executable synthetic artifacts are in the research checkout's
`.scratch/ws10-rounding-spike/`: `rounding.R` with `oracle.py` and
`check.R`; `cash-cap.R` with `cash-oracle.py` and `cash-check.R`. Use
base R and Python; the cut must turn these into repo-native detecting
witnesses before implementation closes. This note contains no private
workload values or records. A final-core private replay remains due.
