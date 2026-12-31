# Independent recomputation of the baseline calibration (2026-12-31)

Role: record. Release lead. The check owed before the A/A calibration of
`1c07054f8` (campaign owner's record at `2c61d20b0` on
`audit/ws3-ws9-v0.3.0`) serves as the campaign baseline.

**Result: HOLDS WITH LIMITS.** Every figure that the timing rows can
reproduce agrees with the record at the printed precision: 30 medians and
ratios, 12 change and noise values, two of the four ratio rows. Nothing
disagrees.

**How.** Codex Sol, medium, read-only, 10:43 to 10:45, 43,703 tokens. The
session received the written record and a column projection of
`aa/attempt-1/raw.csv` (SHA-256
`039390c3eefd877c5356bdb6f91898784e6253a95871f1d23bc5b2dd83f95d6e`; kept:
seq, slot, pair, cell, arm, clock, seconds, outcome, error, exit_status;
160 rows). The other columns name local work labels and host details and
were withheld. It read the rules from the committed harness
(`dev/bench/timing/` at `d5719b543`) and computed with its own code.

**Limits.** Not recomputed: the two later-read ratio rows (0.9955, 0.9999),
which need a measure outside the projected columns; host state; work
labels; session identity. Those rest on the checkers' own output in the
campaign owner's record. An A/A record states validity and noise only and
is never gate evidence.

## The session's answer, verbatim

HOLDS WITH LIMITS

Every number available from the projection agrees at the printed precision. The two later-read ratios and the full checker verdicts require evidence outside the projection.

### Rules

- **Shared checker.** For each cell, take the median of finite, positive `seconds` from `ok` slots separately for each arm. Divide the candidate median by the base median. The ratio is within margin when `abs(ratio − 1) ≤ abs(bound − 1)`. All ten bounds are `1000`, so the margin is `999`. This margin labels the noise observation. `A/A VALID` prints when the full checker records zero failures, and a missing ratio is a failure. `dev/bench/timing/check.R:30–33, 144–148, 205–212, 273–297, 317–319`; `dev/bench/timing/protocols/cut43-diagnostic-records-1/thresholds.csv:2–11`.
- **Cut 43 checker.** For the six invocation cells, match arms by pair and compute `d = 1000 × (candidate seconds − base seconds)`. Change is `median(d)`, noise is `median(abs(d))` from the same A/A window, and a cell is slower beyond noise only if change exceeds noise. The four ratio rows use the candidate median divided by the base median for `later_s` on full table and history, then `first` on full table and history. Each median requires eight positive, finite values. A/A uses the same window for the value and screen. The screen changes a row from `A/A` to `SCREEN` if `abs(ratio − 1) > (limit − 1)/2`, giving margins of `0.30`, `0.025`, `0.025`, and `0.025` in row order. The checker reads these measures from sidecars and checks the named raw clock against its sidecar value. `dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R:25–62, 65–79, 226–257`.

### Independent recomputation

Python found eight candidate and eight base slots in every cell. All 160 slots matched the planned assignments, had outcome `ok` and exit status `0`, and had positive finite timings. All ten ratios were within the shared margin. The projected checks pass.

| Cell | Clock | Candidate median (s) | Base median (s) | Ratio | Change (ms) | Noise (ms) |
|---|---|---:|---:|---:|---:|---:|
| run_sharadar_long | run | 10.9820 | 10.9810 | 1.0001 | 5.6 | 62.6 |
| run_sharadar_short | run | 7.4820 | 7.5978 | 0.9848 | 49.8 | 115.0 |
| run_dense | run | 1.4670 | 1.4592 | 1.0054 | 15.1 | 26.4 |
| sweep_sharadar_short | sweep | 7.9905 | 7.9680 | 1.0028 | 23.6 | 55.7 |
| sweep_dense | sweep | 2.1278 | 2.1369 | 0.9957 | −8.8 | 15.3 |
| run_sharadar_long_unscheduled | run | 23.6648 | 23.7044 | 0.9983 | −31.7 | 82.5 |
| read_full_unscheduled | first | 2.9937 | 2.9983 | 0.9985 | | |
| read_history_unscheduled | first | 3.6694 | 3.6679 | 1.0004 | | |
| read_point_unscheduled | first | 1.5888 | 1.6072 | 0.9886 | | |
| read_full_scheduled | first | 0.7598 | 0.7728 | 0.9831 | | |

No invocation cell was slower beyond noise.

| Ratio row | Record | Recomputed |
|---|---:|---:|
| Later full table | 0.9955 | Requires `later_s` |
| Later history | 0.9999 | Requires `later_s` |
| First full table | 0.9985 | 0.9985 |
| First history | 1.0004 | 1.0004 |

Both recomputed ratio rows pass the Cut 43 screen.

### Disagreements

None. All 30 timing values in the shared table, all 12 change and noise values, and both recomputable ratio rows agree.

### Unverifiable from the projection

- **Host state** — both `CLEAR` reports, power plan and affinity, process identity and creation order, and the post-run host checks.
- **Work labels and sidecars** — `LABELS_EQUAL`, invariant work and requests, and the omitted later-read, validation, and peak measures.
- **Session identity** — attempt and window provenance, both arms’ build, tree and library identities, and the precheck, declaration and input verification. These omissions leave the full `A/A VALID` and `CUT43_AA_RECORDED` claims unverified.