# LDG-3328: installed cold attempt 1

2026-12-07. Windows R 4.6.1 and DuckDB 2.0.1. The source and measured
harness commit was `f5930476`; the installed arms were release rule 4
`71d2684c` (schema 127) and candidate rule 5 `f5930476` (schema 128).
The protocol is [cut33-snapshot-1](../../timing/protocols/cut33-snapshot-1/protocol.md).
The host used the registered High performance plan and `0xFFFF` mask;
the original plan and affinity were restored. Non-default thread slots
used the protocol's harness-only setting on both arms. Every cold slot
measured a fresh public forced-open; no in-process repetition.

[Aggregates](cold-attempt-1.csv): 12 alternating fresh-process pairs per
selected cell in each window, 144/144 slots successful for A/A and for A/B.
The shared checker validated both records. `check-pairs.R` rejected
adoption. A/B paired change is candidate minus base; the peak columns are
medians of the process high-water working set measured before disconnect.
Sharadar arms used separately sealed disposable stores from the same
canonical build and source fingerprint. Store paths and vendor rows are
not part of this record. Raw windows are retained locally under
`.scratch/ws14-cut33/f5930476-cold`, with attempts and observations in
separate directories as required by the protocol.

- Sharadar at one thread: no loss, 3.288 s paired median saving against
  88.585 ms A/A noise; median peak also fell. Four threads are report-only.
- Default Sharadar: 6.074 s paired median saving, but median peak rose
  by 76.896 MiB; the memory condition requires no increase.
- Tiny bars: the A/A window is valid but 14.403 ms noise exceeds the
  5 ms calibration limit. The observed 20.157 ms slowdown is descriptive,
  not a binding slowdown verdict. Tiny facts passes both conditions.

Neither miss is waived. No new cold attempt or dependent ticket was started.

## One-thread growth companion

[Aggregates](growth-attempt-1.csv) for the same installed source commits:
66/66 fresh opens, three observations per arm and size, effective threads
one. From medians at the endpoints, candidate exponents were 0.8950
(instrument-major bars), 0.9725 (date-major bars) and 0.6978 (ordinary
facts). Rule 4 exponents were 0.9536, 0.9594 and 0.9706 respectively.
All three rule-5 exponents are below 1.10. End-of-operation spill bytes
were zero in all slots; they do not prove zero transient spill.

One-thread time disclosure: the synthetic date-major medians were slower
for rule 5 by 2.5 ms at 1M, 5.3 ms at 2M, and 68.7 ms at 5M bars
(5.2001 to 5.2689 s). The 5M median peak fell from 842.2 to 714.3 MiB.
The three-observation growth companion has no per-size A/A calibration;
these timing deltas are descriptive, separate from the installed Sharadar
one-thread result. Raw data is retained locally in
`.scratch/ws14-cut33/f5930476-growth`.

## Correctness checks on the measured candidate

On Ubuntu 24.04 (WSL), the installed `f5930476` pins reproduced with
DuckDB 2.0.0 and 2.0.1. On Windows R 4.6.1, all four focused topics passed
with both versions: snapshot identity and verification, bar validation,
open and trust, and current persistence format. The installed debug
comparison was identical for 11 workloads and 49 outputs; `R CMD build`
succeeded without building the vignettes or manual. The growth pass
resolves the scaling condition from the focused source review.

The ordinary full suite and R CMD check on the final admission candidate,
hosted CI and the fixture and private end-to-end economic comparison are
not claimed by this record. The current candidate is not admitted.
