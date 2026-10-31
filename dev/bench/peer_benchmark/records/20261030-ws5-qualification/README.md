# WS5 native qualification

Frozen installed product891c23c8; seed20260530; initial cash1e7; unit SMA5/10
transition rule. Execution and comparison code: [suite/protocol.md](../../suite/protocol.md).
No product, strategy, numeric bound or frozen cut2 artifact changed.

**Executed:** all four geometries (five workflows each) and N10/100/1000
sessions (five workflows each) completed:20 geometry processes/40 arms,
15 session processes/30 arms. Every session arm returned its actual requested
N books; no corrected-cohort failures, censors or unrun slots. The generic
collector verifies all financial controls against the native reference;
all reduced-output ledgr books match durable retained equity/closed-trade PnL.
Backtrader qualifies trades/balances; PMwR's journal price and PyBroker's
within-pulse order keep those rows decision-only. Ratios remain disabled here.

- input_qualification.* retains actual CSV dimensions/keys/OHLC and full G/V
  funding terms for10x7200,1166x252,20x23400,1166x7200. Exact minute geometry is
 60 synthetic390-label sessions14:31--21:00UTC. It is not exchange-calendar support.
- geometry_* retains original20-process metadata, clocks, sampled phases and
  source paths; per-shape *_controls.rds/*_comparisons.csv are executed checks.
- session_attempts.json/session_session.json are original15-process records;
  session_books/ retains each actual per-book manifest, original clocks and
  environment. session_controls.rds retains15 reference-checked native controls.
- session_scratch_diff.csv is empty after a fresh five-workflow N10 rerun.
  session_cash_reuse_gut.csv derives a672.4213 USD cash/equity change with
  unchanged fills from actual wrong-opening-cash execution. The actual DONE
  refusal is in session_completed_reuse.stderr. Shared count/partial-prefix,
  false-ratio, wrong-record, omitted-peer and insufficient-repeat checks pass.
- session_child_witness/ retains the live128MiB allocating child and its raw
  samples; the guard must flag that child's PID. lifetime_gut.csv/phase_gut.csv
  retain missing/reused identity and absent/empty/recovered phase observations.

Historical interrupted trials remain excluded: geometry7b546d6a had nine
supervised completions, one unsupervised PyBroker and ten unrun after a missing
CIM-birth error (sampler_failure/). N100 atbaa9aba6 completed its native ledgr
books but the observer trimmed an empty phase read; one unsupervised/four unrun
are retained in session_phase_failure/. No clock was rehabilitated or pooled.
The corrected reader marks an empty transition as unobserved. The real-book
zero-prefix test also caught paste0's nonempty zero-length suffix; the shared
checker now accepts an empty observed prefix and rejects an invented count.

session_qualification_source_note.json preserves a separate executor mistake:
qualification launched after an unstaged-evidence commit failed. The unchanged
runtime bytes were committed as22a566e3; recorded launch HEADbaa9aba6 is retained.
Qualification clocks are excluded from performance; measured source must be
committed successfully before launch. All native/raw output directories remain
under TEMP/ledgr-peer-ws5-*; original files were not deleted or overwritten.

Maintainer paused after geometry, resumed2026-10-31 and explicitly allowed
R2300 lines. Actual R1631 including Qmd55, plus unchanged future494 gives
2125/2300; Python607+future714=1321/2000; PS614/650. No hidden helper,
packing or moved R logic. The accepted file plan retains allocation history.

Lane ledger:7985.2919911 prior debit +2906.0735795 corrected session
qualification =10891.3655706 seconds. Reserve/debit2400 seconds for remaining
record processing and independent review: next window starts at
13291.3655706/36000 seconds. This is a conservative budget debit, not measured
performance. No repetition/session clock above is promoted into the forthcoming
controlled measured windows. Independent WS5 close review is pending.
