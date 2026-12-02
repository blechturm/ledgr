# N6 response, round 2

## Speed (target 4.8 to 4.0 s)

| Block | Before (census) | After | How |
| --- | --- | --- | --- |
| LTB-1922 legacy strategy refusal | 0.28 s | about 0.13 s in the suite (0.31 s alone, where the fixture's master is built first) | reads a fresh copy of the shared three_daily fixture and calls `ledgr_experiment()` instead of sealing test_bars through `ledgr_test_run()`; class and literal message unchanged |
| LTB-1935 default horizon on the plan | 0.75 s | unchanged | it seals the one availability-aware snapshot the rule needs; no shared fixture carries facts and nothing runs; a smaller input saves under 0.1 s |
| LTB-1936 corporate-action facts activate nothing | 0.75 s | unchanged | its oracle needs a snapshot whose only facts are corporate actions, so it cannot share LTB-1935's (sessions activate the clock); a one-bar input saves nothing |
| LTB-0145 session calendars | 0.69 s | unchanged | six session-family builds, one through the scalar reference under a mock; about 0.3 s is work, the rest falls on the file's first block; any cut drops a case |

Expected about 4.7 s, short of 4.0. Reaching it would need moving LTB-1935
or LTB-1936 to review, which the brief allows only for durable runs with
another fast detector of the same claim; neither applies, so I left them.

## Round-1 items

- Narrowings LCL-0096 and LCL-0426: acceptance recorded in the ledger notes
  ("accepted by the maintainer, 2026-12-02").
- Still open, not N6's to close: R3-7 (preflight loads `tools`, maintainer),
  LCL-1937's isolated-CRAN skip obligation (disposition), the `ws5` record
  name and path used by test-availability-context.R, and the placement of
  test-availability-facts.R (N1's anchor). See N6-response-1.md, "For the
  integrator".

## Verification

test-strategy-supported-surface.R passes with debug off and on; the other
five fast-lane files pass debug off (unchanged since round 1). A clean
fault-preview run of the changed file passes (LTB-1922 lists no faults).
Claims index regenerates clean. Timings were taken with one R process of
mine on a host shared with other bundles.

## For the integrator

- Speed: N6 lands near 4.7 s, not 4.0; the remaining cost is three snapshot
  seals the rules need (above).
