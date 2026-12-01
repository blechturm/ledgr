# N4 response to round 2 (FIX_BRIEF_2)

## Speed

Fast seconds of N4's seven files: 11.78 in the integrator's census
(`verify1/fast_d0_census.csv`), 8.93 after this round with debug off and 9.06
with debug on (target 9). Measured with N4's fast blocks only, selected and
sourced as the profile runner does, on the installed build, one R process of
mine at a time; other bundles' R processes were running, so the integrator's
quiet-host re-timing is the record.

How: share setup. A new named fixture, `pair_six_daily` (AAA and BBB on six
daily bars, `ledgr_test_make_bars()`; N4's one fixture, end of
`helper-shared-fixtures.R`), replaces nine snapshot builds with a copy of one
sealed master; LTB-1741 reads a copy of the existing `sweep_three` fixture,
which is exactly its three-bar input. A build costs about 0.22 s here, a copy
and open about 0.05 s. No oracle changed and no case was dropped; every
moved block's rule is independent of the bar values (literal IDs, aliases,
refusal messages, or values compared with the same pulse's flat reads).

| Block | Before | After (d0 / d1) | Change |
| --- | --- | --- | --- |
| LTB-1741 | 1.87 | 0.82 / 0.83 | copy of `sweep_three` (same bars) |
| LTB-1736 | 0.99 | 0.81 / 0.93 | copy of `pair_six_daily` (same bars) |
| LTB-0185 | 0.91 | 0.73 / 0.72 | copy of `pair_six_daily` (was four AAA bars) |
| LTB-1738 | 0.76 | 0.52 / 0.55 | copy of `pair_six_daily` (was five AAA bars) |
| LTB-1737 | 0.75 | 0.61 / 0.74 | copy of `pair_six_daily` (was six AAA bars) |
| LTB-0115 | 0.66 | 0.54 / 0.44 | copy of `pair_six_daily` (was 24 AAA bars) |
| LTB-1700 | 0.42 | 0.29 / 0.26 | copy of `pair_six_daily` (was two days) |
| LTB-0112 | 0.34 | 0.17 / 0.29 | copy of `pair_six_daily` (was five AAA bars) |
| LTB-1702 | 0.28 | 0.13 / - | copy of `pair_six_daily` (was five AAA bars) |

The review block LTB-0549 also reads the fixture (same bars as before).

Left as they are, with the reason:

- LTB-1720 (1.04 / 0.93): certifies the 63 recorded witnesses; the work is
  the oracle.
- LTB-0142 (0.61 / 0.59): the exact-mean check on a 1,200-session series at
  width 500 and the seven gap cases are the rule's cases.
- LTB-1706 (0.59 / 0.58): its input (BBB truncated after four bars) carries
  the per-instrument feasibility rule; N4's one fixture is spent.
- No fast block left holds a durable run, so nothing qualifies for the
  move-to-review step.

The refusal cases whose inputs moved to the fixture
(`map_run_collision`, `pulse_retired_features`, `check_factory`,
`pulse_param_missing`) were recorded again on the pin with the new inputs;
`fixtures/features/refusals.csv` came out byte-identical.

Fault preview rerun on the four changed files (clean at d0/b8, d0/b65536 and
d1/b65536, 32 blocks, none failing): every changed block still detects its
declared faults (`preview/N4.csv`, round "review 2"). All seven files pass
with debug off and on.

## Round-1 items

- Narrowings LCL-0112 and LCL-0538: accepted by the maintainer, 2026-12-02;
  recorded in the ledger notes.
- History words in shared helpers (`cut24_certification_*`, `ws43_*`,
  `ws42_*`, the `cut24-certification-outcomes.csv` fixture): left to the
  integrator's rename (decision 4).
- Still open for the integrator: the retired-surface census in
  `test-context-frame-retirement.R` expects 3 hits in
  `tests/testthat/test-indicator-tools.R`; those assertions are in
  `test-context-inspection.R` (LTB-1709). And the maintainer's disposition of
  LCL-1720's TTR witnesses running only where TTR is installed (LTB-1743
  covers the claim without TTR).

## For the integrator

- `helper-shared-fixtures.R` gains one fixture section ("Two-instrument
  six-day feature input", `pair_six_daily`); the suite now has six fixtures.
