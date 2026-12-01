# F5 response to round 2

Every timing below was taken with one R process of mine at a time, on a
shared host where other bundles were also running. The integrator re-times
the suite on a quiet host.

## LCL-0171 restored (decision 2)

`test-fold-finalisation.R` has a new review block, LTB-0171: "a fault at the
terminal append commits nothing and fails the run". It declares LCL-0171,
restored in `tests/claims.yml` with its old scope and promised profile
`review`.

How it works:
- AAA (2 held) ends its labelled lifetime on day 2 of three sessions.
- The block replaces the disposition append, `ledgr_disposition_post()`,
  with a function that raises.

What it asserts:
- `ledgr_run()` fails with that error, and the runs row is not DONE.
- There is no `equity_curve` row and no `run_completion` row.
- The ledger holds only the opening-position CASHFLOW row: no disposition,
  fill or cash change from the failed pulse.
- Replayed from the ledger, AAA's position is still 2, cash is still 1000,
  and one lot is live.

The opening-position row stays because it is committed at the run's first
fold boundary, before the failing pulse. "Commits nothing" is therefore
asserted as "nothing of the failed pulse". The decision text lists "no
ledger rows"; the opening event is the only row, and the block names it
exactly.

Checks:
- The fault preview detects `targets_wrong_refusal` (the old row's fault).
- Clean runs pass at d0 b65536, d1 b65536 and d0 b8.
- The ledger row now reads `LCL-0171:declared`.

## Speed (decision 3): 8.1 s now, target 6.5 s

| Block (s in the quiet census) | Change | After (loaded host, d0 / d1) |
| --- | --- | --- |
| LTB-0215 (0.75) and LTB-0532 (1.10) | Both read one shared run, `so_state_probe()` (see below). | LTB-0215 0.03 / 0.03, LTB-0532 1.08 / 1.03 |
| LTB-0170 (1.15) | Left unchanged. | 1.03 / 1.03 |
| LTB-1313 (1.06) | Left unchanged. | |
| LTB-0866 (0.97) | Left unchanged. | |
| LTB-1311 (0.87) | Left unchanged. | |

**LTB-0215 and LTB-0532.**
- Each block used to build its own declared-state snapshot and run its own
  stateful run.
- Now both read `so_state_probe()`: one snapshot, one pulse inspection (and
  its refused `state_prev` form), and one four-pulse run. The run's strategy
  records `class(ctx$state)` and changes x in place.
- `so_state_probe()` is cached once per process and execution context, the
  same rule as the fold reference runs.
- No case and no oracle changed. LTB-0215's x sequence and its two
  assertions are as before; LTB-0532's pulse-inspection and live-class
  assertions read the same values. The only change is that the `state_prev`
  refusal is captured as its class vector and checked with `%in%`.
- Saving: about 0.8 s.

**Why the others are left:**
- **LTB-0170** is one terminal run on the smallest input that carries its
  claim: three sessions, two holdings, and both lifetimes ending on one
  pulse. Measured warm: the snapshot takes 0.2 s, the run 0.36 s and the
  readers the rest. No other fast block detects LCL-0170, so nothing can
  move.
- **LTB-1313** makes three setup refusals on a fresh `three_daily` copy (the
  copy itself takes 0.05 s). Each `ledgr_run()` refusal costs 0.3 to 0.5 s
  in run setup. The three cases (run, sweep candidate, precedence before a
  later step) are the claim; no other fast block detects it.
- **LTB-0866** reads the cached `sizing_notice` pin reference run (about
  0.9 s). Its invariant block LTB-0867 reads the same cache. The run is the
  reference itself.
- **LTB-1311** measures 0.32 s warm. The census figure includes first-use
  cost in its process. Every case is needed for LCL-1311 (including the
  public-wrapper check added in round 1), and no other fast block detects
  them.

**Expected F5 fast total:** about 7.3 s against the 6.5 s target. The gap
of about 0.8 s sits in blocks whose cost is one durable run or setup
refusal, with no other fast detector.

## Round-1 items closed here

- The narrowings of LCL-0208, LCL-0482 and LCL-0531 now carry "accepted by
  the maintainer, 2026-12-02" in their ledger notes. LCL-0171 is no longer
  narrowed: it is declared again.
- Every other round-1 item in `F5-response-1.md` was already closed in round
  1.

## Verification

- `test-fold-finalisation.R` and `test-fold-strategy-outputs.R` pass in full
  (64 blocks) with debug off and on.
- Fault preview for the changed blocks (LTB-0171, LTB-0215, LTB-0532):
  - Clean runs pass.
  - All 7 fault conditions are detected; they are appended to
    `preview/F5.csv` as part `review2`.
- `tools/generate-claims-index.R` runs clean.

## For the integrator

- Decision 4: F5's files still call the `ws42_*` helpers; the integrator
  renames them.
- LTB-1305, LTB-0136 and LTB-0280 still assume the default publication
  bound.
