# Cut 52 strategy and helper timing

The installed baseline is 19c05266c99693b8524e58fd34af0d61e86d17bb.
Each cell uses 12 paired fresh processes on the registered Windows host,
debug off. Use the shared runner and checker from dev/bench/timing. No
overlay. The library next to timing_arm.txt identifies the product.
Freeze this folder and dev/bench/v0_2_3_cut52_helpers/exchange.R before
the full base versus base calibration. Keep every attempt.

## Registered windows

Use these exact comma-separated lists with --cells, or all for 89 and 90.
The fields are workstream, cell count and cell names in matrix order.

WS86 17 preflight_plain,construct_plain,run_plain,repeat_plain,run_signal,run_10x7200,fold_10x7200,run_500x1260,fold_500x1260,sweep1_plain,sweep2_plain,walk_plain,save_plain,select_plain,promote_plain,inspect_plain,trust_plain

WS87 5 save_plain,select_plain,promote_plain,inspect_plain,trust_plain

WS88 1 repair_plain

WS89 26 preflight_plain,construct_plain,run_plain,repeat_plain,run_signal,run_10x7200,fold_10x7200,run_500x1260,fold_500x1260,sweep1_plain,sweep2_plain,walk_plain,save_plain,select_plain,promote_plain,inspect_plain,trust_plain,repair_plain,run_transition,fold_transition,sweep1_transition,sweep2_transition,run_schur,fold_schur,sweep1_schur,sweep2_schur

WS90 26 preflight_plain,construct_plain,run_plain,repeat_plain,run_signal,run_10x7200,fold_10x7200,run_500x1260,fold_500x1260,sweep1_plain,sweep2_plain,walk_plain,save_plain,select_plain,promote_plain,inspect_plain,trust_plain,repair_plain,run_transition,fold_transition,sweep1_transition,sweep2_transition,run_schur,fold_schur,sweep1_schur,sweep2_schur

A change outside a window is escalated or held explicitly for 90.
No later additions to a window.

## Clocks and work

Each slot seals a fresh store outside the clock. Each matrix row gives
the fixed number n of timed calls. Sum wall seconds across those calls.
Measure through return from the public operation, excluding output
verification and closing handles. For fold cells only, measure inside
ledgr_fold_envelope on a full run and require one entry per run. Restore
the binding on exit. All executions use distinct IDs within the slot
except the deliberate repeat. Worker clocks include dispatch and return.
Each run returns the time series and trade fields to an untimed economic
digest. For sweeps compare equity, trade counts and actual seeds. The
first three fields of the work string are operation, shape and n. The
last is the SHA-256 of the fixed economic projection over all calls.
Each slot must agree with the baseline batches in work.txt. The companion
check validates that record as well as equality within the window.

- The two large books use the Cut 28 crossover, cash 10 million and
  seed 20260530. Small books use 252 synthetic weekdays from Cut 45,
  10 instruments (four for Schur), cash 100000, zero costs and seed 42.
- Plain uses the first target with goals 1 through 8. Signal is LONG
  across the book. Transition limits the move to two units. Schur uses
  trailing returns, lookbacks 10 and 12 and gamma 0.25 and 0.75. Its
  weights apply to the current decision only. For each composed case
  the base runs the written nested function. The candidate must use the
  bundle and return its exact source, kind and identity before timing.
- Preflight reports the plain tier. Construction starts with a sealed
  snapshot and must yield an experiment. Repeat uses an existing
  completed ID. Save writes new sweep IDs and verifies by reopening.
  Select opens and extracts the first row. Promote uses a fresh ID.
  Inspect and trust recover the same run with different permissions.
  Repair deletes the populated curve outside the clock, then measures
  reconstruction and verifies the entire restored equity vector.
- Walk-forward uses unseeded rolling 30-day train and test windows from
  January 1 to March 30, 2020 and three goals shifted per repetition
  to avoid session reuse. Verify test-run economics. Candidate keys
  and intentionally changing evidence are checked outside timing.

## Decision

Target 1.000. The shared checker imposes the outer 1.02 limit. Run
exchange.R with the calibration attempt, then each comparison attempt
and its workstream. Compute the median ratio for all 4096 within-pair
label swaps per calibration cell. Freeze the type 7 quantile at
1 - 0.05/k for each registered window of k cells, capped at 1.02.
No recalibration using candidate times. Gate failure remains failure.
Every ratio over 1.000 requires independent review with attribution,
including inside the measured noise interval. Every added cost needs
matched measurements and offsets on its own path regardless of that
ratio. See the accepted Cut 52 timing_decision and slowdown_review.
The three private memory trials cannot replace any window.
